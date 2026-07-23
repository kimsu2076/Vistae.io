<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>작품 <c:out value="${mode == 'add' ? '등록' : '수정'}"/> - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 900px; margin: 40px auto; padding: 0 20px; }
h1 { color: #1a365d; }
label { display: block; margin-top: 14px; font-weight: bold; }
input, textarea { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #ccc; border-radius: 4px; }
textarea { min-height: 250px; }
.btn { margin-top: 20px; padding: 10px 20px; background: #2b6cb0; color: #fff; border: none; border-radius: 4px; cursor: pointer; margin-right: 8px; text-decoration: none; display: inline-block; }
.btn-danger { background: #c53030; }
.nav a { color: #2b6cb0; text-decoration: none; }
</style>
</head>
<body>
<div class="nav"><a href="<c:url value='/admin/workList.do'/>">← 목록으로</a></div>
<h1>작품 <c:out value="${mode == 'add' ? '등록' : '수정'}"/></h1>

<form action="<c:url value='/admin/workSave.do'/>" method="post">
	<input type="hidden" name="mode" value="<c:out value='${mode}'/>" />

	<label for="uciCode">UCI 코드 <c:if test="${mode == 'add'}">*</c:if></label>
	<input type="text" id="uciCode" name="uciCode" value="<c:out value='${workVO.uciCode}'/>"
		<c:if test="${mode == 'modify'}">readonly</c:if> required />

	<label for="title">제목</label>
	<input type="text" id="title" name="title" value="<c:out value='${workVO.title}'/>" />

	<label for="author">작가</label>
	<input type="text" id="author" name="author" value="<c:out value='${workVO.author}'/>" />

	<label for="genre">장르</label>
	<input type="text" id="genre" name="genre" value="<c:out value='${workVO.genre}'/>" />

	<label for="publicationYear">출판년도</label>
	<input type="text" id="publicationYear" name="publicationYear" value="<c:out value='${workVO.publicationYear}'/>" />

	<label for="text">본문</label>
	<textarea id="text" name="text"><c:out value="${workVO.text}"/></textarea>

	<label for="notes">비고</label>
	<input type="text" id="notes" name="notes" value="<c:out value='${workVO.notes}'/>" />

	<button type="submit" class="btn">저장</button>
	<a href="<c:url value='/admin/workList.do'/>" class="btn" style="background:#718096;">취소</a>
</form>
<c:if test="${mode == 'modify'}">
<form action="<c:url value='/admin/workSave.do'/>" method="post" style="display:inline;"
	onsubmit="return confirm('삭제하시겠습니까?');">
	<input type="hidden" name="mode" value="del" />
	<input type="hidden" name="uciCode" value="<c:out value='${workVO.uciCode}'/>" />
	<button type="submit" class="btn btn-danger">삭제</button>
</form>
</c:if>
</body>
</html>
