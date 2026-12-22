/** Wie in Jenkins kann das Resultat nur schlechter werden. */
class CurrentBuildMock extends LinkedHashMap<String, Object> {

    private static final List<String> ORDER = ['SUCCESS', 'UNSTABLE', 'FAILURE', 'NOT_BUILT', 'ABORTED']

    CurrentBuildMock() {
        super.put('result', 'SUCCESS')
        super.put('currentResult', 'SUCCESS')
    }

    @Override
    Object put(String key, Object value) {
        if (key in ['result', 'currentResult']) {
            assert value in ORDER: "Unbekanntes Build-Resultat: ${value}"
            if (ORDER.indexOf(value) < ORDER.indexOf(get(key))) {
                return get(key)
            }
        }
        return super.put(key, value)
    }

    List getBuildCauses() {
        return [[_class: 'hudson.triggers.TimerTrigger$TimerTriggerCause']]
    }
}
