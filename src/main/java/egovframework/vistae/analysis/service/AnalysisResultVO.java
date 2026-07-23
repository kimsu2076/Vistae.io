package egovframework.vistae.analysis.service;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

public class AnalysisResultVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private String submittedTitle;
	private String submittedAuthor;
	private String submittedText;
	private List<OverallMatchVO> overallMatches = new ArrayList<OverallMatchVO>();
	private List<SentenceMatchVO> sentenceMatches = new ArrayList<SentenceMatchVO>();

	public String getSubmittedTitle() {
		return submittedTitle;
	}

	public void setSubmittedTitle(String submittedTitle) {
		this.submittedTitle = submittedTitle;
	}

	public String getSubmittedAuthor() {
		return submittedAuthor;
	}

	public void setSubmittedAuthor(String submittedAuthor) {
		this.submittedAuthor = submittedAuthor;
	}

	public String getSubmittedText() {
		return submittedText;
	}

	public void setSubmittedText(String submittedText) {
		this.submittedText = submittedText;
	}

	public List<OverallMatchVO> getOverallMatches() {
		return overallMatches;
	}

	public void setOverallMatches(List<OverallMatchVO> overallMatches) {
		this.overallMatches = overallMatches;
	}

	public List<SentenceMatchVO> getSentenceMatches() {
		return sentenceMatches;
	}

	public void setSentenceMatches(List<SentenceMatchVO> sentenceMatches) {
		this.sentenceMatches = sentenceMatches;
	}
}
