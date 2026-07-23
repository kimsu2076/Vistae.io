<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>분석 서버 오류 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 640px; margin: 80px auto; padding: 0 20px; color: #222; }
h1 { color: #2b6cb0; font-size: 22px; }
.badge { display: inline-block; background: #2b6cb0; color: #fff; font-size: 12px; padding: 3px 10px; border-radius: 4px; margin-bottom: 12px; }
.box { background: #ebf8ff; border-left: 4px solid #2b6cb0; padding: 14px 16px; margin: 16px 0; font-size: 14px; line-height: 1.7; }
ul { margin: 8px 0 0 18px; padding: 0; }
code { background: #edf2f7; padding: 1px 6px; border-radius: 3px; }
a { color: #2b6cb0; }
.links { margin-top: 24px; }
.links a { margin-right: 16px; }
.msg { color: #4a5568; font-size: 14px; word-break: break-all; }
</style>
</head>
<body>
<span class="badge">PYTHON ANALYSIS</span>
<h1>유사도 분석 서버 오류</h1>
<p>Python FastAPI 분석 서버 호출에 실패했습니다. 작품 DB 수정 기능과는 별개입니다.</p>

<c:if test="${not empty exception and not empty exception.message}">
	<p class="msg">상세: <c:out value="${exception.message}"/></p>
</c:if>

<div class="box">
	<strong>확인 사항</strong>
	<ul>
		<li>분석 서버 실행 여부:
			<code>cd python-server</code> 후
			<code>uvicorn main:app --host 0.0.0.0 --port 8000</code>
		</li>
		<li>브라우저/터미널에서 <code>http://localhost:8000/health</code> 응답 확인</li>
		<li><code>globals.properties</code> 의 <code>Globals.PythonApiUrl</code> 값</li>
		<li>방화벽·포트(기본 8000) 충돌 여부</li>
	</ul>
</div>

<div class="links">
	<a href="<c:url value='/submit.do'/>">다시 제출하기</a>
	<a href="<c:url value='/admin/workList.do'/>">작품 목록</a>
</div>
</body>
</html>
