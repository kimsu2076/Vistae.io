<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>분석 결과 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 1100px; margin: 40px auto; padding: 0 20px; color: #222; }
h1, h2 { color: #1a365d; }
table { width: 100%; border-collapse: collapse; margin-top: 12px; }
th, td { border: 1px solid #ddd; padding: 10px; text-align: left; vertical-align: top; }
th { background: #edf2f7; }
.sim-high { color: #c53030; font-weight: bold; }
.sim-mid { color: #d69e2e; font-weight: bold; }
.nav { margin-bottom: 16px; display: flex; flex-wrap: wrap; align-items: center; gap: 8px 16px; }
.nav a { color: #2b6cb0; text-decoration: none; }
.nav .status { color: #2f855a; font-size: 13px; font-weight: bold; }
.nav .logout { color: #c53030; }
.btn { display: inline-block; margin-top: 20px; padding: 10px 20px; background: #2b6cb0; color: #fff; text-decoration: none; border-radius: 4px; }
.submitted { background: #f7fafc; padding: 16px; border-radius: 4px; margin-bottom: 24px; }
.note { background: #fffaf0; border-left: 4px solid #dd6b20; padding: 12px 16px; margin: 16px 0; font-size: 14px; }
</style>
</head>
<body>
<div class="nav">
	<a href="<c:url value='/submit.do'/>">다시 제출</a>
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

<h1>유사도 분석 결과</h1>
<div class="note">본 결과는 표절 판결이 아닌 <strong>심의 보조 정보</strong>입니다.</div>

<div class="submitted">
	<strong>제출 작품:</strong>
	<c:out value="${result.submittedTitle}" default="(제목 없음)" />
	<c:if test="${not empty result.submittedAuthor}"> / <c:out value="${result.submittedAuthor}"/></c:if>
</div>

<h2>전체 유사도 (상위 매칭)</h2>
<table>
	<thead>
		<tr>
			<th>UCI 코드</th>
			<th>제목</th>
			<th>작가</th>
			<th>유사도</th>
		</tr>
	</thead>
	<tbody>
		<c:forEach var="match" items="${result.overallMatches}">
			<tr>
				<td><c:out value="${match.uciCode}"/></td>
				<td><c:out value="${match.title}"/></td>
				<td><c:out value="${match.author}"/></td>
				<td>
					<fmt:formatNumber value="${match.similarity * 100}" maxFractionDigits="1"/>%
					<c:choose>
						<c:when test="${match.similarity >= 0.7}"><span class="sim-high"> (높음)</span></c:when>
						<c:when test="${match.similarity >= 0.4}"><span class="sim-mid"> (중간)</span></c:when>
					</c:choose>
				</td>
			</tr>
		</c:forEach>
		<c:if test="${empty result.overallMatches}">
			<tr><td colspan="4">매칭 결과가 없습니다.</td></tr>
		</c:if>
	</tbody>
</table>

<h2>문장 단위 세부 매칭</h2>
<table>
	<thead>
		<tr>
			<th>제출 문장</th>
			<th>매칭 작품</th>
			<th>매칭 문장</th>
			<th>유사도</th>
		</tr>
	</thead>
	<tbody>
		<c:forEach var="match" items="${result.sentenceMatches}">
			<tr>
				<td><c:out value="${match.sourceSentence}"/></td>
				<td><c:out value="${match.targetTitle}"/> (<c:out value="${match.targetUciCode}"/>)</td>
				<td><c:out value="${match.targetSentence}"/></td>
				<td><fmt:formatNumber value="${match.similarity * 100}" maxFractionDigits="1"/>%</td>
			</tr>
		</c:forEach>
		<c:if test="${empty result.sentenceMatches}">
			<tr><td colspan="4">문장 단위 매칭 결과가 없습니다.</td></tr>
		</c:if>
	</tbody>
</table>

<a href="<c:url value='/submit.do'/>" class="btn">새 작품 제출</a>
</body>
</html>
