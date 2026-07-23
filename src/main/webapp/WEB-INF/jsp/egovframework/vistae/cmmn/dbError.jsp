<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>DB 오류 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 640px; margin: 80px auto; padding: 0 20px; color: #222; }
h1 { color: #c53030; font-size: 22px; }
.badge { display: inline-block; background: #c53030; color: #fff; font-size: 12px; padding: 3px 10px; border-radius: 4px; margin-bottom: 12px; }
.box { background: #fff5f5; border-left: 4px solid #c53030; padding: 14px 16px; margin: 16px 0; font-size: 14px; line-height: 1.7; }
ul { margin: 8px 0 0 18px; padding: 0; }
a { color: #2b6cb0; }
.links { margin-top: 24px; }
.links a { margin-right: 16px; }
</style>
</head>
<body>
<span class="badge">DATABASE</span>
<h1>데이터베이스 오류</h1>
<p>MySQL 조회·저장 중 문제가 발생했습니다. <strong>Python 분석 서버와는 무관</strong>합니다.</p>

<div class="box">
	<strong>확인 사항</strong>
	<ul>
		<li>MySQL 서비스가 실행 중인지</li>
		<li><code>globals.properties</code> 의 URL / 계정 / 비밀번호</li>
		<li>스키마·테이블 존재 여부 (<code>ko_literature_testdb.ko_literature_testDB</code>)</li>
		<li>SQL·컬럼명이 실제 테이블 구조와 일치하는지</li>
	</ul>
</div>

<div class="links">
	<a href="<c:url value='/admin/workList.do'/>">작품 목록</a>
	<a href="<c:url value='/submit.do'/>">메인으로</a>
</div>
</body>
</html>
