package egovframework.vistae.work.web;

import java.util.List;
import java.util.Properties;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

import org.springframework.core.io.support.PropertiesLoaderUtils;
import org.springframework.stereotype.Controller;
import org.springframework.ui.ModelMap;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;

import egovframework.vistae.work.service.WorkService;
import egovframework.vistae.work.service.WorkVO;

/**
 * 관리자 작품 DB 관리 (로그인 필요)
 */
@Controller
public class AdminWorkController {

	private static final String SESSION_ADMIN = "adminLoggedIn";

	@Resource(name = "workService")
	private WorkService workService;

	@RequestMapping(value = "/admin/login.do", method = RequestMethod.GET)
	public String loginForm(HttpServletRequest request) {
		// 이미 관리자 세션이 있으면 로그인 화면 대신 목록으로 (메인 왕복 후 재로그인 불필요)
		if (isAdminLoggedIn(request)) {
			return "redirect:/admin/workList.do";
		}
		return "work/admin/login";
	}

	@RequestMapping(value = "/admin/login.do", method = RequestMethod.POST)
	public String login(@RequestParam("adminId") String adminId,
			@RequestParam("adminPassword") String adminPassword,
			HttpServletRequest request, ModelMap model) throws Exception {
		Properties props = PropertiesLoaderUtils.loadAllProperties("egovframework/property/globals.properties");
		String validId = props.getProperty("Globals.AdminId", "admin");
		String validPassword = props.getProperty("Globals.AdminPassword", "admin123");

		if (validId.equals(adminId) && validPassword.equals(adminPassword)) {
			request.getSession().setAttribute(SESSION_ADMIN, Boolean.TRUE);
			return "redirect:/admin/workList.do";
		}

		model.addAttribute("msg", "관리자 인증에 실패했습니다.");
		return "work/admin/login";
	}

	@RequestMapping(value = "/admin/logout.do")
	public String logout(HttpServletRequest request) {
		HttpSession session = request.getSession(false);
		if (session != null) {
			session.invalidate();
		}
		return "redirect:/submit.do";
	}

	@RequestMapping(value = "/admin/workList.do")
	public String workList(@ModelAttribute("workVO") WorkVO workVO, ModelMap model, HttpServletRequest request)
			throws Exception {
		if (!isAdminLoggedIn(request)) {
			return "redirect:/admin/login.do";
		}

		normalizeListParams(workVO);

		int pageUnit = workVO.getPageUnit();
		int pageIndex = workVO.getPageIndex();

		int totCnt = workService.selectWorkListTotCnt(workVO);
		int totalPages = pageUnit > 0 ? (int) Math.ceil((double) totCnt / pageUnit) : 1;
		if (totalPages < 1) {
			totalPages = 1;
		}
		if (pageIndex > totalPages) {
			pageIndex = totalPages;
			workVO.setPageIndex(pageIndex);
		}

		workVO.setFirstIndex((pageIndex - 1) * pageUnit);
		workVO.setRecordCountPerPage(pageUnit);

		List<WorkVO> resultList = workService.selectWorkList(workVO);
		List<String> genreList = workService.selectGenreList();

		model.addAttribute("resultList", resultList);
		model.addAttribute("genreList", genreList);
		model.addAttribute("totCnt", totCnt);
		model.addAttribute("totalPages", totalPages);
		model.addAttribute("pageIndex", pageIndex);
		model.addAttribute("pageUnit", pageUnit);
		model.addAttribute("sortField", workVO.getSortField());
		model.addAttribute("sortOrder", workVO.getSortOrder());

		return "work/admin/workList";
	}

	/**
	 * 페이지 크기·정렬 파라미터 정규화 (허용값만 사용)
	 */
	private void normalizeListParams(WorkVO workVO) {
		int pageIndex = workVO.getPageIndex();
		if (pageIndex < 1) {
			pageIndex = 1;
		}
		workVO.setPageIndex(pageIndex);

		int pageUnit = workVO.getPageUnit();
		if (pageUnit != 10 && pageUnit != 30 && pageUnit != 50 && pageUnit != 100) {
			pageUnit = 10;
		}
		workVO.setPageUnit(pageUnit);
		workVO.setPageSize(pageUnit);

		String sortField = workVO.getSortField();
		if (!"title".equals(sortField) && !"author".equals(sortField)
				&& !"genre".equals(sortField) && !"publicationYear".equals(sortField)
				&& !"uciCode".equals(sortField)) {
			sortField = "uciCode";
		}
		workVO.setSortField(sortField);

		String sortOrder = workVO.getSortOrder();
		if (sortOrder != null) {
			sortOrder = sortOrder.toLowerCase();
		}
		if (!"desc".equals(sortOrder)) {
			sortOrder = "asc";
		}
		workVO.setSortOrder(sortOrder);
	}

	@RequestMapping(value = "/admin/workForm.do", method = RequestMethod.GET)
	public String workForm(@ModelAttribute("workVO") WorkVO workVO, ModelMap model, HttpServletRequest request)
			throws Exception {
		if (!isAdminLoggedIn(request)) {
			return "redirect:/admin/login.do";
		}

		if (workVO.getUciCode() != null && !workVO.getUciCode().isEmpty()) {
			model.addAttribute("workVO", workService.selectWorkByUciCode(workVO));
			model.addAttribute("mode", "modify");
		} else {
			model.addAttribute("mode", "add");
		}

		return "work/admin/workForm";
	}

	@RequestMapping(value = "/admin/workSave.do", method = RequestMethod.POST)
	public String workSave(@ModelAttribute("workVO") WorkVO workVO,
			@RequestParam("mode") String mode, HttpServletRequest request) throws Exception {
		if (!isAdminLoggedIn(request)) {
			return "redirect:/admin/login.do";
		}

		if ("add".equals(mode)) {
			workService.insertWork(workVO);
		} else if ("modify".equals(mode)) {
			workService.updateWork(workVO);
		} else if ("del".equals(mode)) {
			workService.deleteWork(workVO);
		}

		return "redirect:/admin/workList.do";
	}

	private boolean isAdminLoggedIn(HttpServletRequest request) {
		Object loggedIn = request.getSession().getAttribute(SESSION_ADMIN);
		return loggedIn != null && Boolean.TRUE.equals(loggedIn);
	}
}
