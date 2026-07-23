<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>오류 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 600px; margin: 80px auto; padding: 0 20px; }
h1 { color: #c53030; }
</style>
</head>
<body>
<h1>오류가 발생했습니다.</h1>
<p>요청하신 페이지를 처리할 수 없습니다.</p>
<p><a href="<%=request.getContextPath()%>/submit.do">메인으로</a></p>
</body>
</html>
