<%@ page language="java" contentType="text/html; charset=utf-8" pageEncoding="utf-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>작품 관리 - Vistae.io</title>
<style>
body { font-family: 'Malgun Gothic', sans-serif; max-width: 1100px; margin: 40px auto; padding: 0 20px; }
h1 { color: #1a365d; margin: 0; }
table { width: 100%; border-collapse: collapse; margin-top: 12px; }
th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
th { background: #edf2f7; white-space: nowrap; }
th.sortable { cursor: pointer; user-select: none; }
th.sortable:hover { background: #e2e8f0; }
th.sortable a { color: inherit; text-decoration: none; display: inline-flex; align-items: center; gap: 4px; }
.sort-arrow { font-size: 11px; color: #a0aec0; }
.sort-arrow.active { color: #2b6cb0; font-weight: bold; }
.toolbar { display: flex; justify-content: space-between; align-items: center; margin-top: 16px; flex-wrap: wrap; gap: 12px; }
.btn { padding: 8px 16px; background: #2b6cb0; color: #fff; text-decoration: none; border-radius: 4px; border: none; cursor: pointer; display: inline-block; font-size: 14px; }
.btn-sm { padding: 4px 10px; font-size: 13px; }
.search-bar { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; margin-top: 16px; }
.search-bar input[type=text] { padding: 8px; width: 200px; box-sizing: border-box; }
.search-bar select { padding: 8px; }
.list-meta { display: flex; justify-content: space-between; align-items: center; margin-top: 12px; flex-wrap: wrap; gap: 8px; }
.paging { margin-top: 16px; display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.paging a { color: #2b6cb0; text-decoration: none; }
.bottom-actions { margin-top: 16px; display: flex; justify-content: flex-end; }
</style>
</head>
<body>
<div class="toolbar">
	<h1>작품 DB 관리</h1>
	<div>
		<%-- 메인: 세션 유지 (로그아웃과 다름). 로그아웃만 세션 무효화 --%>
		<a href="<c:url value='/submit.do'/>" class="btn btn-sm" style="background:#718096;" title="관리자 로그인 상태를 유지한 채 제출 화면으로 이동합니다.">메인</a>
		<a href="<c:url value='/admin/logout.do'/>" class="btn btn-sm" title="관리자 세션을 종료합니다.">로그아웃</a>
	</div>
</div>

<form id="listForm" class="search-bar" action="<c:url value='/admin/workList.do'/>" method="get">
	<input type="hidden" name="pageIndex" id="pageIndex" value="<c:out value='${pageIndex}'/>" />
	<input type="hidden" name="sortField" id="sortField" value="<c:out value='${sortField}'/>" />
	<input type="hidden" name="sortOrder" id="sortOrder" value="<c:out value='${sortOrder}'/>" />

	<input type="text" name="searchKeyword" value="<c:out value='${workVO.searchKeyword}'/>" placeholder="제목, 작가, UCI 검색" />

	<label for="genre">장르</label>
	<select name="genre" id="genre">
		<option value="">전체 장르</option>
		<c:forEach var="g" items="${genreList}">
			<option value="<c:out value='${g}'/>"
				<c:if test="${workVO.genre == g}">selected</c:if>>
				<c:out value="${g}"/>
			</option>
		</c:forEach>
	</select>

	<button type="submit" class="btn btn-sm" onclick="document.getElementById('pageIndex').value='1';">검색</button>

	<label for="pageUnit">페이지당</label>
	<select name="pageUnit" id="pageUnit" onchange="document.getElementById('pageIndex').value='1'; this.form.submit();">
		<option value="10"  <c:if test="${pageUnit == 10}">selected</c:if>>10개</option>
		<option value="30"  <c:if test="${pageUnit == 30}">selected</c:if>>30개</option>
		<option value="50"  <c:if test="${pageUnit == 50}">selected</c:if>>50개</option>
		<option value="100" <c:if test="${pageUnit == 100}">selected</c:if>>100개</option>
	</select>
</form>

<div class="list-meta">
	<p style="margin:0;">총 <strong><c:out value="${totCnt}"/></strong>건</p>
</div>

<table>
	<thead>
		<tr>
			<th class="sortable">
				<a href="javascript:void(0);" onclick="sortBy('uciCode'); return false;">
					UCI 코드
					<span class="sort-arrow <c:if test="${sortField == 'uciCode' and sortOrder == 'asc'}">active</c:if>">▲</span>
					<span class="sort-arrow <c:if test="${sortField == 'uciCode' and sortOrder == 'desc'}">active</c:if>">▼</span>
				</a>
			</th>
			<th class="sortable">
				<a href="javascript:void(0);" onclick="sortBy('title'); return false;">
					제목
					<span class="sort-arrow <c:if test="${sortField == 'title' and sortOrder == 'asc'}">active</c:if>">▲</span>
					<span class="sort-arrow <c:if test="${sortField == 'title' and sortOrder == 'desc'}">active</c:if>">▼</span>
				</a>
			</th>
			<th class="sortable">
				<a href="javascript:void(0);" onclick="sortBy('author'); return false;">
					작가
					<span class="sort-arrow <c:if test="${sortField == 'author' and sortOrder == 'asc'}">active</c:if>">▲</span>
					<span class="sort-arrow <c:if test="${sortField == 'author' and sortOrder == 'desc'}">active</c:if>">▼</span>
				</a>
			</th>
			<th class="sortable">
				<a href="javascript:void(0);" onclick="sortBy('genre'); return false;">
					장르
					<span class="sort-arrow <c:if test="${sortField == 'genre' and sortOrder == 'asc'}">active</c:if>">▲</span>
					<span class="sort-arrow <c:if test="${sortField == 'genre' and sortOrder == 'desc'}">active</c:if>">▼</span>
				</a>
			</th>
			<th class="sortable">
				<a href="javascript:void(0);" onclick="sortBy('publicationYear'); return false;">
					출판년도
					<span class="sort-arrow <c:if test="${sortField == 'publicationYear' and sortOrder == 'asc'}">active</c:if>">▲</span>
					<span class="sort-arrow <c:if test="${sortField == 'publicationYear' and sortOrder == 'desc'}">active</c:if>">▼</span>
				</a>
			</th>
			<th>관리</th>
		</tr>
	</thead>
	<tbody>
		<c:forEach var="work" items="${resultList}">
			<tr>
				<td><c:out value="${work.uciCode}"/></td>
				<td><c:out value="${work.title}"/></td>
				<td><c:out value="${work.author}"/></td>
				<td><c:out value="${work.genre}"/></td>
				<td><c:out value="${work.publicationYear}"/></td>
				<td>
					<c:url var="editUrl" value="/admin/workForm.do">
						<c:param name="uciCode" value="${work.uciCode}"/>
					</c:url>
					<a href="${editUrl}" class="btn btn-sm">수정</a>
				</td>
			</tr>
		</c:forEach>
		<c:if test="${empty resultList}">
			<tr><td colspan="6">등록된 작품이 없습니다.</td></tr>
		</c:if>
	</tbody>
</table>

<div class="paging">
	<c:if test="${pageIndex > 1}">
		<a href="javascript:void(0);" onclick="goPage(${pageIndex - 1}); return false;">이전</a>
	</c:if>
	<span>페이지 <c:out value="${pageIndex}"/> / <c:out value="${totalPages}"/></span>
	<c:if test="${pageIndex < totalPages}">
		<a href="javascript:void(0);" onclick="goPage(${pageIndex + 1}); return false;">다음</a>
	</c:if>
</div>

<div class="bottom-actions">
	<a href="<c:url value='/admin/workForm.do'/>" class="btn">신규 등록</a>
</div>

<script>
function goPage(page) {
	document.getElementById('pageIndex').value = page;
	document.getElementById('listForm').submit();
}

function sortBy(field) {
	var currentField = document.getElementById('sortField').value;
	var currentOrder = document.getElementById('sortOrder').value;
	var nextOrder = 'asc';
	if (currentField === field) {
		nextOrder = (currentOrder === 'asc') ? 'desc' : 'asc';
	}
	document.getElementById('sortField').value = field;
	document.getElementById('sortOrder').value = nextOrder;
	document.getElementById('pageIndex').value = '1';
	document.getElementById('listForm').submit();
}
</script>
</body>
</html>
