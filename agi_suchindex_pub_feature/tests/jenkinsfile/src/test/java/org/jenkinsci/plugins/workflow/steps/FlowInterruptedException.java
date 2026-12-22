package org.jenkinsci.plugins.workflow.steps;

/** Minimaler Ersatz für die Jenkins-Klasse: wird bei Build-Abbruch und bei Ablauf von timeout geworfen. */
public class FlowInterruptedException extends InterruptedException {
}
