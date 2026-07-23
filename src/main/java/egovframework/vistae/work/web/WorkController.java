package egovframework.vistae.work.web;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;

import org.springframework.dao.DataAccessException;

import egovframework.vistae.analysis.service.AnalysisResultVO;
import egovframework.vistae.analysis.service.AnalysisService;
import egovframework.vistae.analysis.service.PythonAnalysisException;
import egovframework.vistae.work.service.WorkVO;

/**
 * 일반 사용자 작품 제출 및 유사도 분석 결과 조회 (로그인 불필요)
 * 관리자 세션이 있으면 네비게이션에 관리 메뉴·로그아웃을 표시한다.
 */
@Controller
public class WorkController {

	/** AdminWorkController 와 동일한 세션 키 */
	private static final String SESSION_ADMIN = "adminLoggedIn";

	@Resource(name = "analysisService")
	private AnalysisService analysisService;

	@RequestMapping(value = "/submit.do", method = RequestMethod.GET)
	public String submitForm(@ModelAttribute("workVO") WorkVO workVO, HttpServletRequest request, ModelMap model) {
		model.addAttribute("adminLoggedIn", isAdminLoggedIn(request));
		return "work/submitForm";
	}

	@RequestMapping(value = "/submit.do", method = RequestMethod.POST)
	public String submitAnalyze(@ModelAttribute("workVO") WorkVO workVO, HttpServletRequest request, ModelMap model)
			throws Exception {
		model.addAttribute("adminLoggedIn", isAdminLoggedIn(request));
		try {
			AnalysisResultVO result = analysisService.analyzeWork(workVO);
			model.addAttribute("result", result);
			return "work/result";
		} catch (PythonAnalysisException ex) {
			// 분석 서버 전용 오류 화면
			model.addAttribute("exception", ex);
			return "cmmn/analysisError";
		} catch (DataAccessException ex) {
			// 분석 전 DB 작품 목록 조회 실패
			model.addAttribute("exception", ex);
			return "cmmn/dbError";
		}
	}

	private boolean isAdminLoggedIn(HttpServletRequest request) {
		HttpSession session = request.getSession(false);
		if (session == null) {
			return false;
		}
		return Boolean.TRUE.equals(session.getAttribute(SESSION_ADMIN));
	}
}
