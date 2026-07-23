package egovframework.vistae.analysis.web;

import javax.annotation.Resource;

import org.springframework.dao.DataAccessException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

import egovframework.vistae.analysis.service.AnalysisResultVO;
import egovframework.vistae.analysis.service.AnalysisService;
import egovframework.vistae.analysis.service.PythonAnalysisException;
import egovframework.vistae.work.service.WorkVO;

/**
 * 유사도 분석 전용 엔드포인트 (WorkController와 동일 분석 로직)
 */
@Controller
public class AnalysisController {

	@Resource(name = "analysisService")
	private AnalysisService analysisService;

	@RequestMapping(value = "/analysis.do", method = RequestMethod.POST)
	public String analyze(@ModelAttribute("workVO") WorkVO workVO, ModelMap model) throws Exception {
		try {
			AnalysisResultVO result = analysisService.analyzeWork(workVO);
			model.addAttribute("result", result);
			return "work/result";
		} catch (PythonAnalysisException ex) {
			model.addAttribute("exception", ex);
			return "cmmn/analysisError";
		} catch (DataAccessException ex) {
			model.addAttribute("exception", ex);
			return "cmmn/dbError";
		}
	}
}
