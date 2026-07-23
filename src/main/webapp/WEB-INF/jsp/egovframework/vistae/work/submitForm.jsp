<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>작품 제출 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 900px; margin: 40px auto; padding: 0 20px; color: #222; }
h1 { color: #1a365d; }
label { display: block; margin-top: 16px; font-weight: bold; }
input[type=text], textarea { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px; box-sizing: border-box; }
textarea { min-height: 300px; resize: vertical; }
.btn { margin-top: 20px; padding: 12px 24px; background: #2b6cb0; color: #fff; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
.btn:hover { background: #2c5282; }
.nav { margin-bottom: 24px; display: flex; flex-wrap: wrap; align-items: center; gap: 8px 16px; }
.nav a { color: #2b6cb0; text-decoration: none; }
.nav .status { color: #2f855a; font-size: 13px; font-weight: bold; }
.nav .logout { color: #c53030; }
.desc { color: #555; line-height: 1.6; }
.note { background: #ebf8ff; border-left: 4px solid #3182ce; padding: 12px 16px; margin: 16px 0; font-size: 14px; color: #2c5282; }
</style>
</head>
<body>
<div class="nav">
	<a href="<c:url value='/submit.do'/>">작품 제출</a>
	<c:choose>
		<c:when test="${adminLoggedIn}">
			<span class="status">관리자 로그인 중</span>
			<a href="<c:url value='/admin/workList.do'/>">작품 관리</a>
			<a href="<c:url value='/admin/logout.do'/>" class="logout">로그아웃</a>
		</c:when>
		<c:otherwise>
			<a href="<c:url value='/admin/login.do'/>">관리자 로그인</a>
		</c:otherwise>
	</c:choose>
</div>

<h1>Vistae.io</h1>
<p class="desc">저작권 심의 보조 AI 유사도 분석 플랫폼입니다. 로그인 없이 작품을 제출하면 기존 DB와 유사도를 분석합니다.</p>
<div class="note">※ 분석 결과는 표절 판결이 아닌 <strong>심의 보조 정보</strong>로 제공됩니다.</div>

<form action="<c:url value='/submit.do'/>" method="post">
	<label for="title">작품 제목</label>
	<input type="text" id="title" name="title" placeholder="제목을 입력하세요" />

	<label for="author">작가</label>
	<input type="text" id="author" name="author" placeholder="작가명을 입력하세요" />

	<label for="text">작품 본문 <span style="color:#c53030">*</span></label>
	<textarea id="text" name="text" required placeholder="분석할 작품 본문을 입력하세요"></textarea>

	<button type="submit" class="btn">유사도 분석 시작</button>
</form>
</body>
</html>
