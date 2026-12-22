package hudson;

/** Minimaler Ersatz für die Jenkins-Klasse, damit das Jenkinsfile ohne jenkins-core geladen werden kann. */
public class AbortException extends java.io.IOException {
    public AbortException(String message) {
        super(message);
    }
}
