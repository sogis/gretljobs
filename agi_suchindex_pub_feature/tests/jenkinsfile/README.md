# Tests für Jenkinsfiles

Testet die Ablauflogik von `agi_suchindex_pub_feature/Jenkinsfile` mit
[JenkinsPipelineUnit](https://github.com/jenkinsci/JenkinsPipelineUnit), ohne Jenkins und ohne Datenbank.

```
cd agi_suchindex_pub_feature/tests/jenkinsfile
gradle test
```

Voraussetzung: Gradle und ein JDK 21 (wird von Gradle automatisch gefunden, wenn es z.B. mit SDKMAN installiert ist).

Alle Jenkins-Steps (`sh`, `node`, `git`, ...) sind Mocks. **Nicht** geprüft werden deshalb die Script-Sandbox,
das Verhalten von Agents, Containern und Plugins sowie die GRETL-Jobs selbst.

> [!IMPORTANT]
> Die Gradle-Dateien dieses Projekts dürfen nicht direkt in `agi_suchindex_pub_feature/` oder einem anderen Ordner
> auf oberster Ebene liegen: Der Job-Generator erstellt aus jedem
> `*/*.gradle` einen GRETL-Job.
