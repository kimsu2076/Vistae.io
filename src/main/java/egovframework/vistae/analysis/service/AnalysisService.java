package egovframework.vistae.analysis.service;

import egovframework.vistae.work.service.WorkVO;

public interface AnalysisService {

	AnalysisResultVO analyzeWork(WorkVO submittedWork) throws Exception;
}
