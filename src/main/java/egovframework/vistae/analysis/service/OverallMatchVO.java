package egovframework.vistae.analysis.service;

import java.io.Serializable;

public class OverallMatchVO implements Serializable {

	private static final long serialVersionUID = 1L;

	private String uciCode;
	private String title;
	private String author;
	private double similarity;

	public String getUciCode() {
		return uciCode;
	}

	public void setUciCode(String uciCode) {
		this.uciCode = uciCode;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getAuthor() {
		return author;
	}

	public void setAuthor(String author) {
		this.author = author;
	}

	public double getSimilarity() {
		return similarity;
	}

	public void setSimilarity(double similarity) {
		this.similarity = similarity;
	}
}
