package egovframework.vistae.analysis.service;

import java.io.Serializable;

public class SentenceMatchVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private String sourceSentence;
	private String targetUciCode;
	private String targetTitle;
	private String targetSentence;
	private double similarity;

	public String getSourceSentence() {
		return sourceSentence;
	}

	public void setSourceSentence(String sourceSentence) {
		this.sourceSentence = sourceSentence;
	}

	public String getTargetUciCode() {
		return targetUciCode;
	}

	public void setTargetUciCode(String targetUciCode) {
		this.targetUciCode = targetUciCode;
	}

	public String getTargetTitle() {
		return targetTitle;
	}

	public void setTargetTitle(String targetTitle) {
		this.targetTitle = targetTitle;
	}

	public String getTargetSentence() {
		return targetSentence;
	}

	public void setTargetSentence(String targetSentence) {
		this.targetSentence = targetSentence;
	}

	public double getSimilarity() {
		return similarity;
	}

	public void setSimilarity(double similarity) {
		this.similarity = similarity;
	}
}
