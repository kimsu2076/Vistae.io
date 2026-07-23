package egovframework.vistae.analysis.service;

/**
 * Python FastAPI 유사도 분석 서버 연동 실패 시 사용.
 * SimpleMappingExceptionResolver 가 analysisError.jsp 로 매핑한다.
 */
public class PythonAnalysisException extends RuntimeException {

	private static final long serialVersionUID = 1L;

	public PythonAnalysisException(String message) {
		super(message);
	}

	public PythonAnalysisException(String message, Throwable cause) {
		super(message, cause);
	}
}
