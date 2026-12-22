# Aktualisierung des Feature-Suchindexes

Mit Jenkins werden alle **Publikationsjobs mit definierter Suche** durchsucht und jeweils nur dir Publikationstasks `updateSearchIndex*` ausgeführt.

> [!TIP]
> Dieser Jobs kann generisch für das Starten von gewissen Tasks verwendet werden.

> [!IMPORTANT]
> Wichtig dabei ist, dass diese gestarteten Tasks kein *dependsOn* oder ähnliche Vernetzung mit anderen Tasks haben. Die Tasks müssen isoliert gestartet werden können.


## Parameter

| Parameter | Standardwert | Beschreibung |
|---|---|---|
| `UPDATE_FEATURES` | nicht gesetzt | Muss gesetzt sein, sonst wird nichts ausgeführt. |
| `TASK_NAME` | `updateSearchIndex` | Ausgeführt werden alle Default-Tasks, deren Name diesen Text enthält. |
| `JOB_FILTER` | nicht gesetzt | Nur die GRETL-Jobs gemäss `JOB_FILTER_NAME` berücksichtigen. |
| `JOB_FILTER_NAME` | `ada_archaeologie_pub` | Name des GRETL-Jobs, Platzhalter sind möglich (z.B. `afu_*`). |

## Ablauf

1. Auf dem Standard-Agent (`gretl`) werden alle GRETL-Jobs ermittelt, in deren Gradle-Datei `TASK_NAME` vorkommt. Multi-Project-Builds werden immer geprüft.
2. Pro GRETL-Job werden mit `gretl tasks` die Default-Tasks abgefragt und die passenden ausgeführt. Tasks, die nicht in `defaultTasks` stehen, werden nicht berücksichtigt.
3. GRETL-Jobs mit einem `nodeLabel` in `job.properties` (z.B. `gretl-3.2`) laufen anschliessend auf dem entsprechenden Agent. Ist dieser nicht innert der Wartezeit (`agentWaitMinutes` im Jenkinsfile) verfügbar, werden seine Jobs übersprungen.
4. Am Schluss listet eine Zusammenfassung im Log die fehlerhaften und die nicht ausgeführten GRETL-Jobs auf.

Ein Fehler in einem GRETL-Job oder auf einem Agent stoppt die übrigen Jobs nicht.

| Resultat | Bedeutung |
|---|---|
| `SUCCESS` | Alle gefundenen Tasks wurden ausgeführt (oder `UPDATE_FEATURES` war nicht gesetzt). Fehler bei der Abfrage von Multi-Project-Builds erscheinen nur in der Zusammenfassung. |
| `UNSTABLE` | Es wurden keine passenden Tasks gefunden, z.B. wegen eines Tippfehlers in `JOB_FILTER_NAME`. |
| `FAILURE` | Mindestens ein GRETL-Job ist fehlgeschlagen oder wurde nicht ausgeführt. |
| `ABORTED` | Der Build wurde abgebrochen. |

## Voraussetzung für die GRETL-Jobs

`gretl tasks` muss ohne zusätzliche Parameter funktionieren. Properties, die nur im Jenkinsfile des jeweiligen GRETL-Jobs gesetzt werden, müssen im `build.gradle` deshalb optional sein, z.B. mit `findProperty('bfsnr')`. Für die Processing-DB (`dbUriProcessing` usw.) setzt das Jenkinsfile Platzhalter.

## Tests

Die Ablauflogik des Jenkinsfiles lässt sich lokal ohne Jenkins testen, siehe [tests/jenkinsfile](tests/jenkinsfile/README.md).
