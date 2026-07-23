<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>관리자 로그인 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 400px; margin: 80px auto; padding: 0 20px; }
h1 { color: #1a365d; font-size: 22px; }
label { display: block; margin-top: 14px; font-weight: bold; }
input { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #ccc; border-radius: 4px; }
.btn { margin-top: 20px; width: 100%; padding: 12px; background: #2b6cb0; color: #fff; border: none; border-radius: 4px; cursor: pointer; }
.msg { color: #c53030; margin-top: 12px; }
.nav { margin-bottom: 20px; }
.nav a { color: #2b6cb0; text-decoration: none; }
</style>
</head>
<body>
<div class="nav"><a href="<c:url value='/submit.do'/>">← 메인으로 (로그인 전 상태 유지)</a></div>
<h1>관리자 로그인</h1>
<p style="color:#555;font-size:14px;line-height:1.5;">작품 DB 등록·수정용 관리자 계정입니다. 일반 사용자 제출(/submit.do)은 로그인 없이 이용할 수 있습니다.</p>
<c:if test="${not empty msg}"><p class="msg"><c:out value="${msg}"/></p></c:if>
<form action="<c:url value='/admin/login.do'/>" method="post">
	<label for="adminId">아이디</label>
	<input type="text" id="adminId" name="adminId" required />
	<label for="adminPassword">비밀번호</label>
	<input type="password" id="adminPassword" name="adminPassword" required />
	<button type="submit" class="btn">로그인</button>
</form>
</body>
</html>
