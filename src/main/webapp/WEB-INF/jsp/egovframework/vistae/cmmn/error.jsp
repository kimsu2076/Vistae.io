<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>오류 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 640px; margin: 80px auto; padding: 0 20px; color: #222; }
h1 { color: #718096; font-size: 22px; }
.badge { display: inline-block; background: #718096; color: #fff; font-size: 12px; padding: 3px 10px; border-radius: 4px; margin-bottom: 12px; }
a { color: #2b6cb0; margin-right: 16px; }
</style>
</head>
<body>
<span class="badge">GENERAL</span>
<h1>처리 중 오류가 발생했습니다.</h1>
<p>분류되지 않은 오류입니다. 잠시 후 다시 시도해 주세요.</p>
<p>
	<a href="<c:url value='/submit.do'/>">메인으로</a>
	<a href="<c:url value='/admin/workList.do'/>">작품 목록</a>
</p>
</body>
</html>
