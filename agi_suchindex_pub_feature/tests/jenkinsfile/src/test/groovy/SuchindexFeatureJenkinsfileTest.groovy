import com.lesfurets.jenkins.unit.declarative.DeclarativePipelineTest
import hudson.AbortException
import org.jenkinsci.plugins.workflow.steps.FlowInterruptedException
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir

import java.nio.file.FileSystems
import java.nio.file.Path

/**
 * Testet die Ablauflogik von agi_suchindex_pub_feature/Jenkinsfile. Alle Jenkins-Steps sind Mocks;
 * die GRETL-Jobs liegen als kleine Attrappen in einem temporären Workspace.
 */
class SuchindexFeatureJenkinsfileTest extends DeclarativePipelineTest {

    static final String JENKINSFILE = 'agi_suchindex_pub_feature/Jenkinsfile'

    @TempDir
    File workspace

    // Verhalten der Mocks
    Map<String, String> defaultTasks = [:]          // Job -> Default-Tasks gemäss 'gretl tasks'
    Map<String, Closure> onRun = [:]                // Job -> Aktion beim Ausführen der Tasks
    Map<String, Closure> onTasks = [:]              // Job -> Aktion bei 'gretl tasks'
    Map<String, Closure> onNode = [:]               // Label -> Aktion beim Anfordern des Agents
    Map<String, Closure> onGit = [:]                // Label -> Aktion beim Checkout
    Map<String, Closure> onContainer = [:]          // Label -> Aktion beim Betreten des Containers
    Closure onSleep = null                          // Aktion beim sleep-Step (vor bzw. während eines Jobs)
    long now = 0
    Integer timeoutMinutes = null                   // Wert des aktiven timeout-Steps

    // Aufzeichnung
    List<String> runs = []                          // "<Label>: <Job>: <Befehl>" für ausgeführte Tasks
    List<String> queried = []                       // Jobs, für die 'gretl tasks' aufgerufen wurde
    List<Map> checkouts = []                        // [label, url, branch]
    List<String> log = []
    List<String> agents = []
    List<Map> mails = []
    private List<String> nodeStack = []
    private List<String> dirStack = []
    private List<String> containerStack = []

    @Override
    @BeforeEach
    void setUp() {
        scriptRoots = [System.getProperty('repoRoot')] as String[]
        super.setUp()

        binding.setVariable('currentBuild', new CurrentBuildMock())
        binding.setVariable('env', [GIT_REPO_URL: 'https://example.org/repo.git'])
        [JOB_NAME: 'agi_suchindex_pub_feature', BUILD_DISPLAY_NAME: '#1', RUN_DISPLAY_URL: 'https://example.org/1'].each { k, v ->
            binding.setVariable(k, v)
        }
        addParam('UPDATE_FEATURES', true)

        System.metaClass.static.currentTimeMillis = { -> now }
        registerSteps()
    }

    @AfterEach
    void tearDown() {
        GroovySystem.metaClassRegistry.removeMetaClass(System)
    }

    private void registerSteps() {
        helper.registerAllowedMethod('echo', [String]) { String m -> log << m; println m }
        helper.registerAllowedMethod('error', [String]) { String m -> throw new AbortException(m) }
        helper.registerAllowedMethod('sleep', [Map]) { Map m -> onSleep?.call() }
        helper.registerAllowedMethod('git', [Map]) { Map m ->
            checkouts << [label: nodeStack.last(), url: m.url, branch: m.branch.toString()]
            onGit[nodeStack.last()]?.call()
        }
        helper.registerAllowedMethod('node', [String, Closure]) { String label, Closure c ->
            agents << label
            onNode[label]?.call()
            nodeStack.push(label)
            try { helper.callClosure(c) } finally { nodeStack.pop() }
        }
        helper.registerAllowedMethod('timeout', [Map, Closure]) { Map m, Closure c ->
            assert m.unit == 'MINUTES'
            timeoutMinutes = m.time as Integer
            try { helper.callClosure(c) } finally { timeoutMinutes = null }
        }
        helper.registerAllowedMethod('container', [String, Closure]) { String name, Closure c ->
            onContainer[nodeStack.last()]?.call()
            containerStack.push(name)
            try { helper.callClosure(c) } finally { containerStack.pop() }
        }
        helper.registerAllowedMethod('dir', [String, Closure]) { String path, Closure c ->
            dirStack.push(path)
            try { helper.callClosure(c) } finally { dirStack.pop() }
        }
        helper.registerAllowedMethod('findFiles', [Map]) { Map m ->
            def matcher = FileSystems.default.getPathMatcher("glob:${m.glob}")
            Path root = workspace.toPath()
            List<String> paths = []
            workspace.eachFileRecurse { f ->
                def rel = root.relativize(f.toPath())
                if (f.file && matcher.matches(rel)) paths << rel.toString()
            }
            return paths.sort().collect { [path: it] } as Object[]
        }
        helper.registerAllowedMethod('fileExists', [String]) { String p -> new File(workspace, p).exists() }
        helper.registerAllowedMethod('readFile', [Map]) { Map m -> new File(workspace, m.file as String).getText('UTF-8') }
        helper.registerAllowedMethod('sh', [Map]) { Map m ->
            assert m.script == 'gretl tasks' && m.returnStdout
            assertGretlEnvironment()
            queried << dirStack.last()
            onTasks[dirStack.last()]?.call()
            def tasks = defaultTasks[dirStack.last()]
            return "Tasks runnable from root project\n" + (tasks ? "Default tasks: ${tasks}\n" : '')
        }
        helper.registerAllowedMethod('sh', [String]) { String cmd ->
            assertGretlEnvironment()
            runs << "${nodeStack.last()}: ${dirStack.last()}: ${cmd}".toString()
            onRun[dirStack.last()]?.call()
        }
        helper.registerAllowedMethod('emailext', [Map]) { Map m -> mails << m }
        helper.registerAllowedMethod('emailextrecipients', [List]) { 'requestor' }
        helper.registerAllowedMethod('requestor', []) { 'requestor' }
    }

    // ---------------------------- Hilfsmethoden ----------------------------

    private void job(String name, String tasks = 'publishPub, updateSearchIndex_1', String nodeLabel = null) {
        def dir = new File(workspace, name)
        dir.mkdirs()
        new File(dir, 'build.gradle').text = "defaultTasks ${tasks}"
        if (nodeLabel) {
            new File(dir, 'job.properties').text = "logRotator.numToKeep=15\nnodeLabel=${nodeLabel}\n"
        }
        defaultTasks[name] = tasks
    }

    /** gretl muss im Container 'gretl' laufen, und die Properties der Processing-DB müssen gesetzt sein. */
    private void assertGretlEnvironment() {
        assert containerStack == ['gretl']
        def env = binding.getVariable('env')
        ['dbUriProcessing', 'dbUserProcessing', 'dbPwdProcessing'].each {
            assert env["ORG_GRADLE_PROJECT_${it}".toString()]: "${it} ist nicht gesetzt"
        }
    }

    private static Closure fail(String message) {
        return { throw new AbortException(message) }
    }

    private static Closure interrupt() {
        return { throw new FlowInterruptedException() }
    }

    private String getResult() {
        return binding.getVariable('currentBuild').result
    }

    private static String run(String label, String job, String tasks = 'updateSearchIndex_1') {
        return "${label}: ${job}: gretl ${tasks} --console=plain"
    }

    private void assertLogged(String text) {
        assert log.any { it.contains(text) }: "Nicht im Log: ${text}"
    }

    /** Erwartet, dass der Build abgebrochen wird, also die Exception bis zur Pipeline durchgereicht wird. */
    private void runAborted() {
        Throwable thrown = null
        try {
            runScript(JENKINSFILE)
        } catch (Throwable t) {
            thrown = t
        }
        assert thrown != null: 'Build wurde nicht abgebrochen'
        assert result == 'ABORTED'
        assert log.count { it.contains('Build wurde abgebrochen') } == 1
    }

    // -------------------------------- Tests --------------------------------

    @Test
    void 'ohne UPDATE_FEATURES wird nichts ausgeführt'() {
        job('a_pub')
        addParam('UPDATE_FEATURES', false, true)

        runScript(JENKINSFILE)

        assert result == 'SUCCESS'
        assert agents.isEmpty()
        assert runs.isEmpty()
    }

    @Test
    void 'Jobs laufen auf dem Agent gemäss nodeLabel und nur mit passenden Tasks'() {
        job('a_pub', 'publishPub, updateSearchIndex_1, updateSearchIndex_2')
        job('b_pub', 'publishPub, updateSearchIndex_1', 'gretl-3.2')
        job('c_pub', 'publishPub')

        runScript(JENKINSFILE)

        assert result == 'SUCCESS'
        assert runs == [
            run('gretl', 'a_pub', 'updateSearchIndex_1 updateSearchIndex_2'),
            run('gretl-3.2', 'b_pub')
        ]
        assert mails.isEmpty()
        assert queried == ['a_pub', 'b_pub']: 'Jobs ohne passenden Task sollen nicht abgefragt werden'
        assertLogged('Gefundene GRETL-Jobs: 3')
        assertLogged("GRETL-Jobs mit Task 'updateSearchIndex': 2")
        assertLogged('Fehlerhafte GRETL-Jobs: 0')
        assertLogged('Erfolgreich ausgeführte Tasks: 3')
    }

    @Test
    void 'TASK_NAME bestimmt die ausgeführten Tasks'() {
        job('a_pub', 'publishPub, updateSearchIndex_1')
        addParam('TASK_NAME', ' publishPub ')

        runScript(JENKINSFILE)

        assert result == 'SUCCESS'
        assert runs == [run('gretl', 'a_pub', 'publishPub')]
    }

    @Test
    void 'ohne BRANCH wird main ausgecheckt'() {
        job('a_pub')

        runScript(JENKINSFILE)

        assert checkouts == [[label: 'gretl', url: 'https://example.org/repo.git', branch: 'main']]
    }

    @Test
    void 'BRANCH gilt für alle Agents'() {
        job('a_pub', 'updateSearchIndex_1', 'gretl-3.2')
        addParam('BRANCH', 'mein_branch')

        runScript(JENKINSFILE)

        assert checkouts == ['gretl', 'gretl-3.2'].collect {
            [label: it, url: 'https://example.org/repo.git', branch: 'mein_branch']
        }
    }

    @Test
    void 'JOB_FILTER schränkt die Jobs ein'() {
        job('afu_a_pub')
        job('afu_b_pub')
        job('agi_c_pub')
        addParam('JOB_FILTER', true)
        addParam('JOB_FILTER_NAME', '../afu_*')

        runScript(JENKINSFILE)

        assert result == 'SUCCESS'
        assert runs == [run('gretl', 'afu_a_pub'), run('gretl', 'afu_b_pub')]
    }

    @Test
    void 'fehlgeschlagener Task wird gezählt und der nächste Job läuft weiter'() {
        job('a_pub')
        job('b_pub')
        onRun['a_pub'] = fail('script returned exit code 1')

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl', 'a_pub'), run('gretl', 'b_pub')]
        assertLogged('Fehlerhafte GRETL-Jobs: 1')
        assert log.contains('  ❌ a_pub')
        assert mails.size() == 1
    }

    @Test
    void 'Fehler bei gretl tasks und fehlende Default-Tasks werden gezählt'() {
        job('a_pub')
        job('b_pub')
        job('c_pub')
        onTasks['a_pub'] = fail('script returned exit code 1')
        defaultTasks['b_pub'] = null

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl', 'c_pub')]
        assertLogged('Fehlerhafte GRETL-Jobs: 2')
        assert log.containsAll(['  ❌ a_pub', '  ❌ b_pub'])
    }

    @Test
    void 'Multi-Project-Build ohne Default-Tasks ist kein Fehler'() {
        job('a_pub')
        job('multi')
        new File(workspace, 'multi/settings.gradle').text = ''
        defaultTasks['multi'] = null

        runScript(JENKINSFILE)

        assert result == 'SUCCESS'
        assert runs == [run('gretl', 'a_pub')]
        assertLogged('Fehlerhafte GRETL-Jobs: 0')
    }

    @Test
    void 'Checkout-Fehler auf einem Agent stoppt die übrigen Agents nicht'() {
        job('a_pub')
        job('b_pub', 'updateSearchIndex_1', 'gretl-3.2')
        job('c_pub', 'updateSearchIndex_1', 'gretl-4')
        onGit['gretl-3.2'] = fail('checkout failed')

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl', 'a_pub'), run('gretl-4', 'c_pub')]
        assert log.contains("  ❌ b_pub (nicht ausgeführt, Agent 'gretl-3.2')")
        assertLogged('Zusammenfassung')
    }

    @Test
    void 'Container-Fehler auf dem Standard-Agent stoppt die übrigen Agents nicht'() {
        job('a_pub')
        job('b_pub', 'updateSearchIndex_1', 'gretl-3.2')
        onContainer['gretl'] = fail('container not found')

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl-3.2', 'b_pub')]
        assert log.contains("  ❌ a_pub (nicht ausgeführt, Agent 'gretl')")
    }

    @Test
    void 'bei einem Agent-Fehler mittendrin gelten nur die restlichen Jobs als nicht ausgeführt'() {
        job('a_pub')
        job('b_pub')
        job('c_pub')
        onSleep = { if (runs.size() == 1) throw new AbortException('agent offline') }

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl', 'a_pub')]
        assert log.findAll { it.startsWith('  ❌') } == [
            "  ❌ b_pub (nicht ausgeführt, Agent 'gretl')",
            "  ❌ c_pub (nicht ausgeführt, Agent 'gretl')"
        ]
    }

    @Test
    void 'nicht verfügbarer Agent wird nach Ablauf der Wartezeit übersprungen'() {
        job('a_pub', 'updateSearchIndex_1', 'gretl-3.2')
        job('b_pub', 'updateSearchIndex_1', 'gretl-4')
        Integer waited = null
        onNode['gretl-3.2'] = {
            assert timeoutMinutes != null: 'Warten auf den Agent ist nicht durch ein timeout begrenzt'
            waited = timeoutMinutes
            now += waited * 60 * 1000
            throw new FlowInterruptedException()
        }

        runScript(JENKINSFILE)

        assert result == 'FAILURE'
        assert runs == [run('gretl-4', 'b_pub')]
        assertLogged("Agent 'gretl-3.2' nach ${waited} Minuten nicht verfügbar")
        assert log.contains("  ❌ a_pub (nicht ausgeführt, Agent 'gretl-3.2')")
    }

    @Test
    void 'Abbruch beim Warten auf einen Agent bricht den Build ab'() {
        job('a_pub', 'updateSearchIndex_1', 'gretl-3.2')
        job('b_pub', 'updateSearchIndex_1', 'gretl-4')
        onNode['gretl-3.2'] = interrupt()

        runAborted()

        assert runs.isEmpty()
    }

    @Test
    void 'Exit-Code 143 bricht den Build ab'() {
        job('a_pub')
        job('b_pub')
        job('c_pub', 'updateSearchIndex_1', 'gretl-3.2')
        onRun['a_pub'] = fail('script returned exit code 143')

        runAborted()

        assert runs == [run('gretl', 'a_pub')]
    }

    @Test
    void 'Exit-Code 130 bricht den Build ab'() {
        job('a_pub')
        job('b_pub')
        onRun['a_pub'] = fail('script returned exit code 130')

        runAborted()

        assert runs == [run('gretl', 'a_pub')]
    }

    @Test
    void 'Abbruch während gretl tasks bricht den Build ab'() {
        job('a_pub')
        job('b_pub')
        onTasks['a_pub'] = interrupt()

        runAborted()

        assert runs.isEmpty()
    }

    @Test
    void 'Filter ohne Treffer ergibt UNSTABLE'() {
        job('a_pub')
        addParam('JOB_FILTER', true)
        addParam('JOB_FILTER_NAME', 'gibt_es_nicht')

        runScript(JENKINSFILE)

        assert result == 'UNSTABLE'
        assert runs.isEmpty()
        assertLogged('Keine passenden Tasks gefunden')
        assert mails.size() == 1
    }
}
