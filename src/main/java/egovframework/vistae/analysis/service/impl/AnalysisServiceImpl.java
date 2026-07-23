package egovframework.vistae.analysis.service.impl;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.StringReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;

import javax.annotation.Resource;
import javax.json.Json;
import javax.json.JsonArray;
import javax.json.JsonObject;
import javax.json.JsonReader;
import javax.json.JsonValue;

import org.egovframe.rte.fdl.cmmn.EgovAbstractServiceImpl;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.support.PropertiesLoaderUtils;
import org.springframework.stereotype.Service;

import egovframework.vistae.analysis.service.AnalysisResultVO;
import egovframework.vistae.analysis.service.AnalysisService;
import egovframework.vistae.analysis.service.OverallMatchVO;
import egovframework.vistae.analysis.service.PythonAnalysisException;
import egovframework.vistae.analysis.service.SentenceMatchVO;
import egovframework.vistae.work.service.WorkService;
import egovframework.vistae.work.service.WorkVO;

/**
 * Python FastAPI 분석 서버 호출 (KR-SBERT 유사도 분석)
 */
@Service("analysisService")
public class AnalysisServiceImpl extends EgovAbstractServiceImpl implements AnalysisService {

	private static final Logger LOGGER = LoggerFactory.getLogger(AnalysisServiceImpl.class);

	@Resource(name = "workService")
	private WorkService workService;

	@Override
	public AnalysisResultVO analyzeWork(WorkVO submittedWork) throws Exception {
		// 비교 대상 작품 로드 (실패 시 DataAccessException → dbError.jsp)
		WorkVO searchVO = new WorkVO();
		searchVO.setRecordCountPerPage(0);
		List<WorkVO> works = workService.selectWorkList(searchVO);

		// Python FastAPI 호출 (실패 시 PythonAnalysisException → analysisError.jsp)
		String pythonApiUrl = getPythonApiUrl();
		String requestBody = buildRequestJson(submittedWork, works);

		String responseJson;
		try {
			responseJson = callPythonApi(pythonApiUrl + "/analyze", requestBody);
		} catch (PythonAnalysisException ex) {
			throw ex;
		} catch (Exception ex) {
			LOGGER.error("Python analysis server call failed", ex);
			throw new PythonAnalysisException(
					"Python 분석 서버에 연결할 수 없습니다. 서버 실행 여부와 주소를 확인하세요. (" + ex.getMessage() + ")",
					ex);
		}

		AnalysisResultVO result;
		try {
			result = parseResponse(responseJson);
		} catch (Exception ex) {
			LOGGER.error("Python analysis response parse failed", ex);
			throw new PythonAnalysisException("분석 서버 응답을 해석하지 못했습니다. (" + ex.getMessage() + ")", ex);
		}

		result.setSubmittedTitle(submittedWork.getTitle());
		result.setSubmittedAuthor(submittedWork.getAuthor());
		result.setSubmittedText(submittedWork.getText());

		return result;
	}

	private String getPythonApiUrl() throws Exception {
		Properties props = PropertiesLoaderUtils.loadAllProperties("egovframework/property/globals.properties");
		String url = props.getProperty("Globals.PythonApiUrl", "http://localhost:8000");
		if (url.endsWith("/")) {
			url = url.substring(0, url.length() - 1);
		}
		return url;
	}

	private String buildRequestJson(WorkVO submittedWork, List<WorkVO> works) {
		javax.json.JsonArrayBuilder worksBuilder = Json.createArrayBuilder();
		for (WorkVO work : works) {
			worksBuilder.add(Json.createObjectBuilder()
					.add("uci_code", nullToEmpty(work.getUciCode()))
					.add("title", nullToEmpty(work.getTitle()))
					.add("author", nullToEmpty(work.getAuthor()))
					.add("text", nullToEmpty(work.getText())));
		}

		return Json.createObjectBuilder()
				.add("title", nullToEmpty(submittedWork.getTitle()))
				.add("author", nullToEmpty(submittedWork.getAuthor()))
				.add("text", nullToEmpty(submittedWork.getText()))
				.add("works", worksBuilder)
				.build()
				.toString();
	}

	private String callPythonApi(String apiUrl, String requestBody) throws Exception {
		URL url = new URL(apiUrl);
		HttpURLConnection conn = (HttpURLConnection) url.openConnection();
		conn.setRequestMethod("POST");
		conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
		conn.setDoOutput(true);
		conn.setConnectTimeout(30000);
		conn.setReadTimeout(180000);

		try (OutputStream os = conn.getOutputStream()) {
			os.write(requestBody.getBytes(StandardCharsets.UTF_8));
		}

		int status = conn.getResponseCode();
		BufferedReader reader;
		if (status >= 200 && status < 300) {
			reader = new BufferedReader(new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8));
		} else {
			reader = new BufferedReader(new InputStreamReader(conn.getErrorStream(), StandardCharsets.UTF_8));
		}

		StringBuilder sb = new StringBuilder();
		String line;
		while ((line = reader.readLine()) != null) {
			sb.append(line);
		}
		reader.close();
		conn.disconnect();

		if (status < 200 || status >= 300) {
			LOGGER.error("Python API error: status={}, body={}", status, sb.toString());
			throw new PythonAnalysisException("Python 분석 서버 호출 실패 (HTTP " + status + ")");
		}

		return sb.toString();
	}

	private AnalysisResultVO parseResponse(String responseJson) {
		AnalysisResultVO result = new AnalysisResultVO();

		try (JsonReader reader = Json.createReader(new StringReader(responseJson))) {
			JsonObject root = reader.readObject();

			JsonArray overallArray = root.getJsonArray("overall_matches");
			if (overallArray != null) {
				List<OverallMatchVO> overallMatches = new ArrayList<OverallMatchVO>();
				for (JsonValue value : overallArray) {
					JsonObject item = value.asJsonObject();
					OverallMatchVO match = new OverallMatchVO();
					match.setUciCode(getString(item, "uci_code"));
					match.setTitle(getString(item, "title"));
					match.setAuthor(getString(item, "author"));
					match.setSimilarity(getDouble(item, "similarity"));
					overallMatches.add(match);
				}
				result.setOverallMatches(overallMatches);
			}

			JsonArray sentenceArray = root.getJsonArray("sentence_matches");
			if (sentenceArray != null) {
				List<SentenceMatchVO> sentenceMatches = new ArrayList<SentenceMatchVO>();
				for (JsonValue value : sentenceArray) {
					JsonObject item = value.asJsonObject();
					SentenceMatchVO match = new SentenceMatchVO();
					match.setSourceSentence(getString(item, "source_sentence"));
					match.setTargetUciCode(getString(item, "target_uci_code"));
					match.setTargetTitle(getString(item, "target_title"));
					match.setTargetSentence(getString(item, "target_sentence"));
					match.setSimilarity(getDouble(item, "similarity"));
					sentenceMatches.add(match);
				}
				result.setSentenceMatches(sentenceMatches);
			}
		}

		return result;
	}

	private String nullToEmpty(String value) {
		return value != null ? value : "";
	}

	private String getString(JsonObject obj, String key) {
		if (!obj.containsKey(key) || obj.isNull(key)) {
			return "";
		}
		return obj.getString(key, "");
	}

	private double getDouble(JsonObject obj, String key) {
		if (!obj.containsKey(key) || obj.isNull(key)) {
			return 0.0;
		}
		return obj.getJsonNumber(key).doubleValue();
	}
}
