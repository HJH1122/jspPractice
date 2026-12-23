<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>페이지 관리</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>

        .stat-value {
            margin: 0;
            font-size: 28px;
            font-weight: 700;
        }

        .stat-note {
            margin: 10px 0 0;
            font-size: 12px;
            color: var(--muted);
        }

        .grid {
            display: grid;
            grid-template-columns: 1.6fr 1fr;
            gap: 16px;
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 16px;
        }

        .section-title {
            margin: 0;
            font-size: 18px;
        }

        .section-desc {
            margin: 6px 0 0;
            color: var(--muted);
            font-size: 13px;
        }

        .filters {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            align-items: center;
        }

        .filters input,
        .filters select,
        .field input,
        .field select,
        .field textarea {
            width: 100%;
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 11px 12px;
            font-size: 14px;
            background: #fff;
            color: var(--text);
        }

        .filters input:focus,
        .filters select:focus,
        .field input:focus,
        .field select:focus,
        .field textarea:focus {
            outline: 2px solid rgba(34, 113, 177, 0.18);
            border-color: var(--accent);
        }

        .filters input {
            flex: 1 1 200px;
            min-width: 0;
        }

        .filters select {
            flex: 0 0 150px;
            min-width: 0;
        }

        .field-row { display: grid; gap: 12px; }

        .field {
            display: grid;
            gap: 8px;
        }

        .field label {
            font-size: 13px;
            font-weight: 600;
        }

        .field textarea {
            min-height: 140px;
            resize: vertical;
        }

        .conditional-field[hidden] {
            display: none;
        }

        .two-col {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 12px;
        }

        .table-wrap { overflow-x: auto; }

        .table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }

        .table th,
        .table td {
            padding: 14px 12px;
            border-bottom: 1px solid var(--border);
            text-align: left;
            vertical-align: top;
        }

        .table th {
            color: var(--muted);
            font-weight: 600;
            background: #fafafa;
        }

        .table tr:hover td { background: #fcfcfc; }

        .badge {
            display: inline-flex;
            align-items: center;
            height: 28px;
            padding: 0 10px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 700;
        }

        .badge.success {
            background: rgba(0, 163, 42, 0.12);
            color: var(--success);
        }

        .badge.warning {
            background: rgba(219, 166, 23, 0.14);
            color: #8a6d00;
        }

        .badge.danger {
            background: rgba(214, 54, 56, 0.12);
            color: var(--danger);
        }

        .badge.neutral {
            background: rgba(100, 105, 112, 0.12);
            color: var(--muted);
        }

        .row-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .mini-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-width: 68px;
            height: 30px;
            padding: 0 10px;
            border-radius: 6px;
            border: 1px solid var(--border);
            background: #fff;
            color: var(--text);
            text-decoration: none;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .mini-button.danger { color: var(--danger); }
        .mini-button.active {
            background: var(--accent);
            border-color: var(--accent);
            color: #fff;
        }
        .mini-button:disabled {
            opacity: 0.55;
            cursor: not-allowed;
        }

        .notice {
            margin-bottom: 16px;
            padding: 14px 16px;
            border: 1px solid rgba(34, 113, 177, 0.18);
            border-radius: 10px;
            background: var(--accent-soft);
            color: var(--accent);
            font-size: 13px;
            line-height: 1.6;
        }

        .site-select {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 18px;
            color: var(--muted);
            font-size: 14px;
            font-weight: 600;
        }

        .site-select select {
            min-height: 40px;
            padding: 0 12px;
            border: 1px solid var(--border);
            border-radius: 6px;
            background: #fff;
            color: var(--text);
            font: inherit;
        }

        .empty-state {
            padding: 18px;
            border: 1px dashed var(--border);
            border-radius: 10px;
            color: var(--muted);
            font-size: 14px;
            background: #fcfcfc;
        }

        .form-actions {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
            margin-top: 8px;
        }

        .muted-line {
            color: var(--muted);
            font-size: 12px;
            line-height: 1.5;
        }

        .pagination {
            margin-top: 16px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
            padding-top: 14px;
            border-top: 1px solid var(--border);
        }

        .pagination-info {
            font-size: 13px;
            color: var(--muted);
        }

        .pagination-form {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
            align-items: center;
        }

        .pagination-spacer {
            width: 8px;
        }

        @media (max-width: 1100px) {
            .layout,
            .summary,
            .grid,
            .two-col {
                grid-template-columns: 1fr;
            }

            .topbar,
            .panel-header {
                align-items: flex-start;
                flex-direction: column;
            }

            .toolbar { justify-content: flex-start; }
            .pagination { align-items: flex-start; }
        }
        .ck-editor__editable {
            min-height: 400px;
        }

        .menu-group {
            margin: 2px 0;
        }

        .menu-group-toggle {
            display: flex;
            width: 100%;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            border: 0;
            border-left: 4px solid transparent;
            background: transparent;
            color: rgba(255, 255, 255, 0.82);
            font: inherit;
            font-size: 14px;
            text-align: left;
            cursor: pointer;
        }

        .menu-group-toggle:hover,
        .menu-group-toggle:focus-visible {
            background: rgba(255, 255, 255, 0.06);
            color: #fff;
            outline: none;
        }

        .menu-group-toggle[aria-expanded="true"] {
            color: #fff;
        }

        .menu-chevron {
            width: 8px;
            height: 8px;
            margin-right: 2px;
            border-right: 1px solid currentColor;
            border-bottom: 1px solid currentColor;
            transform: rotate(45deg);
            transition: transform 0.15s ease;
        }

        .menu-group-toggle[aria-expanded="true"] .menu-chevron {
            transform: rotate(225deg);
        }

        .menu-submenu {
            margin: 0;
            padding: 0 0 6px;
            list-style: none;
        }

        .menu-submenu[hidden] {
            display: none;
        }

        .menu-leaf {
            display: block;
            padding: 9px 24px 9px 42px;
            border-left: 4px solid transparent;
            color: rgba(255, 255, 255, 0.68);
            font-size: 13px;
        }

        .menu-leaf.active {
            border-left-color: var(--accent);
            background: rgba(255, 255, 255, 0.06);
            color: #fff;
        }

        a.menu-leaf:hover,
        a.menu-leaf:focus-visible {
            background: rgba(255, 255, 255, 0.06);
            color: #fff;
            outline: none;
        }

        .menu-leaf-unavailable {
            color: rgba(255, 255, 255, 0.45);
        }
    </style>
</head>
<body>
<c:url value="/main" var="mainUrl"/>
<c:url value="/site/main-page" var="siteMainPageUrl"/>
<c:url value="/posts" var="postsUrl"/>
<c:url value="/pages" var="pagesUrl"/>
<c:url value="/pages/search" var="searchUrl"/>
<c:url value="/pages/save" var="saveUrl"/>
<c:url value="/pages/delete" var="deleteUrl"/>

<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${pageContext.request.contextPath}/main" style="color: inherit; text-decoration: none;"><c:out value="${systemName}"/></a></h1>
            <p class="brand-subtitle">WordPress 스타일 관리 화면</p>
        </div>
        <nav class="menu" aria-label="관리 메뉴">
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-content">
                    <span>콘텐츠</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-content">
                    <li><a class="menu-leaf active" href="${pagesUrl}" aria-current="page">페이지</a></li>
                    <li><a class="menu-leaf" href="${postsUrl}">게시글</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/categories">카테고리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/tags">태그</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/comments">댓글</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-media">
                    <span>미디어</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-media" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media">미디어 라이브러리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media/files">파일 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-site">
                    <span>사이트</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-site" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/management">사이트 관리</a></li>
                    <li><a class="menu-leaf" href="${siteMainPageUrl}">메인 페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/menu">메뉴 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/banner">배너 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/popup">팝업 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-statistics">
                    <span>통계</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-statistics" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/statistics/visitors">방문자 통계</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/statistics/content">콘텐츠 통계</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/settings">사이트 설정</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/admin/settings">관리자 설정</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/admin/system-settings">시스템 설정</a></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">페이지 관리</h2>
                <p class="page-desc">
                    <strong><c:out value="${currentSite.siteName}"/></strong> 사이트의 페이지를 조회·관리합니다.
                </p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드로 이동</a>
                <a class="button ghost" href="${pagesUrl}">새 페이지 작성</a>
            </div>
        </div>

        <form id="managed-site-form" method="post">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
            <input type="hidden" name="returnUrl" value="${pagesUrl}">
            <label class="site-select">
                관리 사이트
                <select id="managed-site" aria-label="관리 사이트 선택">
                    <c:forEach items="${sites}" var="site">
                        <option value="${pageContext.request.contextPath}/site/select/${site.siteId}"
                                ${site.siteId eq currentSite.siteId ? 'selected' : ''}>
                            <c:out value="${site.siteName}"/>
                        </option>
                    </c:forEach>
                </select>
            </label>
        </form>

        <c:if test="${not empty message}">
            <div class="notice"><c:out value="${message}"/></div>
        </c:if>

        <section class="summary">
            <div class="card">
                <p class="stat-label">전체 페이지</p>
                <p class="stat-value">${totalCount}</p>
                <p class="stat-note">현재 등록된 페이지 수</p>
            </div>
            <div class="card">
                <p class="stat-label">발행됨</p>
                <p class="stat-value">${publishedCount}</p>
                <p class="stat-note">외부에 노출되는 페이지</p>
            </div>
            <div class="card">
                <p class="stat-label">예약됨</p>
                <p class="stat-value">${scheduledCount}</p>
                <p class="stat-note">시간 지정 발행 상태</p>
            </div>
            <div class="card">
                <p class="stat-label">초안</p>
                <p class="stat-value">${draftCount}</p>
                <p class="stat-note">아직 공개되지 않은 페이지</p>
            </div>
        </section>

        <div class="grid">
            <section class="card">
                <div class="panel-header">
                    <div>
                        <h3 class="section-title">페이지 목록</h3>
                        <p class="section-desc">검색과 상태 필터를 적용한 페이지 목록입니다.</p>
                    </div>
                    <form class="filters" method="post" action="${searchUrl}">
                        <input type="text" name="query" placeholder="제목, 슬러그, 내용 검색" value="${fn:escapeXml(query)}">
                        <select name="status">
                            <option value="" <c:if test="${empty status}">selected</c:if>>전체 상태</option>
                            <c:forEach items="${statusOptions}" var="statusOption">
                                <option value="${statusOption.value}" <c:if test="${status eq statusOption.value}">selected</c:if>>${statusOption.label}</option>
                            </c:forEach>
                        </select>
                        <input type="hidden" name="page" value="1">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <button class="button primary" type="submit">검색</button>
                    </form>
                </div>

                <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th style="width: 22%;">제목</th>
                            <th>슬러그</th>
                            <th>상태</th>
                            <th>상위 페이지</th>
                            <th>작성자</th>
                            <th>수정일</th>
                            <th style="width: 18%;">작업</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:choose>
                            <c:when test="${empty pageRows}">
                                <tr>
                                    <td colspan="7">
                                        <div class="empty-state">조건에 맞는 페이지가 없습니다.</div>
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${pageRows}" var="pageRow">
                                    <tr data-id="${pageRow.id}" data-slug="${fn:escapeXml(pageRow.slug)}">
                                        <td>
                                            <strong><c:out value="${pageRow.title}"/></strong><br>
                                            <span class="muted-line"><c:out value="${pageRow.summary}"/></span>
                                        </td>
                                        <td><c:out value="${pageRow.slug}"/></td>
                                        <td><span class="badge ${pageRow.statusCssClass}">${pageRow.statusLabel}</span></td>
                                        <td><c:out value="${empty pageRow.parentTitle ? '-' : pageRow.parentTitle}"/></td>
                                        <td><c:out value="${pageRow.author}"/></td>
                                        <td><c:out value="${pageRow.updatedAtDisplay}"/></td>
                                        <td>
                                            <div class="row-actions">
                                                <c:url value="/pages/${pageRow.id}" var="editPageUrl">
                                                    <c:param name="query" value="${query}"/>
                                                    <c:param name="status" value="${status}"/>
                                                    <c:param name="page" value="${page}"/>
                                                </c:url>
                                                <a class="mini-button" href="${editPageUrl}">수정</a>
                                                <form method="post" action="${deleteUrl}" style="margin: 0; display: inline;">
                                                    <input type="hidden" name="id" value="${pageRow.id}">
                                                    <input type="hidden" name="returnQuery" value="${query}">
                                                    <input type="hidden" name="returnStatus" value="${status}">
                                                    <input type="hidden" name="returnPage" value="${page}">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                    <button class="mini-button danger delete-button" type="submit">삭제</button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                        </tbody>
                    </table>
                </div>

                
                <div class="pagination">
                    <div class="pagination-info">
                        총 ${totalCount}개 중 ${page} / ${totalPages}페이지
                    </div>

                    <form class="pagination-form" method="post" action="${searchUrl}">
                        <input type="hidden" name="query" value="${fn:escapeXml(query)}">
                        <input type="hidden" name="status" value="${status}">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                        <button class="mini-button" type="submit" name="page" value="${page - 1}"
                                <c:if test="${!hasPrev}">disabled</c:if>>
                            이전
                        </button>

                        <c:forEach begin="${startPage}" end="${endPage}" var="pageNo">
                            <button class="mini-button ${pageNo eq page ? 'active' : ''}"
                                    type="submit"
                                    name="page"
                                    value="${pageNo}"
                                    <c:if test="${pageNo eq page}">disabled</c:if>>
                                ${pageNo}
                            </button>
                        </c:forEach>

                        <button class="mini-button" type="submit" name="page" value="${page + 1}"
                                <c:if test="${!hasNext}">disabled</c:if>>
                            다음
                        </button>
                    </form>
                </div>
                
            </section>

            <aside class="card">
                <div class="panel-header">
                    <div>
                        <c:choose>
                            <c:when test="${empty pageForm.id}">
                                <h3 class="section-title">새 페이지 작성</h3>
                                <p class="section-desc">새 페이지를 등록하거나 기존 페이지를 수정합니다.</p>
                            </c:when>
                            <c:otherwise>
                                <h3 class="section-title">페이지 수정</h3>
                                <p class="section-desc">선택한 페이지의 내용을 업데이트합니다.</p>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>

                <form id="page-form" method="post" action="${saveUrl}"
                      data-default-author="${fn:escapeXml(draftPage.author)}"
                      data-default-sort-order="${draftPage.sortOrder}"
                      data-initial-published-at="${pageForm.publishedAtInputValue}">
                    <input type="hidden" name="id" value="${pageForm.id}">
                    <input type="hidden" name="returnQuery" value="${query}">
                    <input type="hidden" name="returnStatus" value="${status}">
                    <input type="hidden" name="returnPage" value="${page}">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">

                    <div class="field-row">
                        <div class="field">
                            <label for="title">제목</label>
                            <input id="title" type="text" name="title" value="${fn:escapeXml(pageForm.title)}" placeholder="페이지 제목을 입력하세요" maxlength="100" required>
                        </div>

                        <div class="field">
                            <label for="slug">슬러그</label>
                            <input id="slug" type="text" name="slug" value="${fn:escapeXml(pageForm.slug)}" placeholder="예: about-us">
                        </div>

                        <div class="two-col">
                            <div class="field">
                                <label for="author">작성자</label>
                                <input id="author" type="text" name="author" value="${fn:escapeXml(pageForm.author)}" placeholder="작성자" readonly>
                            </div>
                            <div class="field">
                                <label for="sortOrder">정렬 순서</label>
                                <input id="sortOrder" type="number" name="sortOrder" value="${pageForm.sortOrder}" min="1">
                            </div>
                        </div>

                        <div class="two-col">
                            <div class="field">
                                <label for="status">상태</label>
                                <select id="status" name="status">
                                    <c:forEach items="${statusOptions}" var="statusOption">
                                        <option value="${statusOption.value}" <c:if test="${pageForm.status eq statusOption}">selected</c:if>>${statusOption.label}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="field">
                                <label for="parentId">상위 페이지</label>
                                <select id="parentId" name="parentId">
                                    <option value="">없음</option>
                                    <c:forEach items="${parentOptions}" var="parentPage">
                                        <c:if test="${empty pageForm.id or parentPage.id ne pageForm.id}">
                                            <option value="${parentPage.id}" <c:if test="${pageForm.parentId eq parentPage.id}">selected</c:if>>${parentPage.title}</option>
                                        </c:if>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>

                        <div class="field">
                            <label style="display:flex; align-items:center; gap:8px;">
                                <input type="checkbox" name="mainPage" value="true" <c:if test="${pageForm.mainPage}">checked</c:if>>
                                메인 페이지에 노출
                            </label>
                            <p class="muted-line">메인 페이지 구성 연동용으로 홈 화면에 노출할 페이지를 지정합니다.</p>
                        </div>

                        <div class="field conditional-field" id="scheduledAtField" hidden>
                            <label for="publishedAt">예약 발행 시각</label>
                            <input id="publishedAt" type="datetime-local" name="publishedAt" value="${pageForm.publishedAtInputValue}" step="60">
                            <p class="muted-line">예약됨 상태일 때만 사용됩니다.</p>
                        </div>

                        <div class="field">
                            <label for="thumbnailUrl">대표 이미지 URL</label>
                            <div class="thumbnail-input-group">
                                <input id="thumbnailUrl" type="text" name="thumbnailUrl" value="${fn:escapeXml(pageForm.thumbnailUrl)}" placeholder="https://example.com/page-image.jpg">
                                <button type="button" class="button" id="open-media-picker">미디어목록에서 선택</button>
                            </div>
                        </div>

                        <div class="field">
                            <label for="summary">요약</label>
                            <textarea id="summary" name="summary" placeholder="목록에 표시될 간단한 설명"><c:out value="${pageForm.summary}"/></textarea>
                        </div>

                        <div class="field">
                            <label for="content">본문</label>
                            <textarea id="content" name="content" placeholder="페이지 본문을 입력하세요"><c:out value="${pageForm.content}"/></textarea>
                        </div>

                        <p class="muted-line">본문은 CKEditor로 작성됩니다.</p>

                        <div class="form-actions">
                            <button class="button primary" type="submit">저장</button>

                            <c:if test="${empty pageForm.id}">
                                <button class="button ghost" type="button" id="new-page-button">
                                    초기화
                                </button>
                            </c:if>
                        </div>
                    </div>
                </form>
            </aside>
        </div>
    </main>
</div>

<div class="media-picker-modal" id="media-picker-modal" style="position:fixed; inset:0; background:rgba(17,24,39,0.45); display:none; align-items:center; justify-content:center; z-index:1000;">
    <div class="media-picker-dialog" style="width:min(840px, calc(100vw - 32px)); max-height:80vh; overflow:auto; background:#fff; border:1px solid var(--border); border-radius:12px; padding:18px; box-shadow:0 20px 40px rgba(0,0,0,0.2);">
        <div class="media-picker-header" style="display:flex; justify-content:space-between; align-items:center; gap:10px; margin-bottom:16px;">
            <h3 style="margin:0; font-size:18px;">미디어 목록에서 선택</h3>
            <button type="button" class="media-picker-close" id="close-media-picker" aria-label="닫기" style="border:1px solid var(--border); background:#fff; border-radius:8px; width:34px; height:34px; cursor:pointer;">×</button>
        </div>
        <div class="media-picker-list" style="display:grid; grid-template-columns: repeat(auto-fill, minmax(180px, 1fr)); gap:12px;">
            <c:choose>
                <c:when test="${empty mediaItems}">
                    <div class="empty-media" style="grid-column:1 / -1; padding:18px; border:1px dashed var(--border); border-radius:10px; color:var(--muted);">업로드된 미디어가 없습니다.</div>
                </c:when>
                <c:otherwise>
                    <c:forEach items="${mediaItems}" var="item">
                        <div class="media-picker-item" style="border:1px solid var(--border); border-radius:10px; padding:10px; display:grid; gap:8px; background:#fcfcfc;">
                            <img class="media-picker-thumb" src="<c:out value='${not empty item.thumbnailUrl ? item.thumbnailUrl : item.fileUrl}' />" alt="<c:out value='${item.altText}' />" onerror="this.style.display='none'" style="width:100%; height:110px; object-fit:cover; border-radius:8px; background:#f3f3f3;">
                            <div class="media-picker-title" style="font-weight:600; font-size:14px;"><c:out value="${item.title}" /></div>
                            <div class="media-picker-name" style="font-size:12px; color:var(--muted);"><c:out value="${item.originalFilename}" /></div>
                            <div class="media-picker-type" style="font-size:12px; color:var(--muted);"><c:out value="${item.fileType}" /></div>
                            <button type="button" class="button media-picker-select media-select" data-media-url="<c:out value='${not empty item.thumbnailUrl ? item.thumbnailUrl : item.fileUrl}' />" style="width:100%;">대표 이미지로 사용</button>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>
<!-- CKEditor CDN -->
<script src="https://cdn.ckeditor.com/ckeditor5/41.4.2/classic/ckeditor.js"></script>

<script>
    (function () {
        const form = document.getElementById('page-form');
        const statusSelect = document.getElementById('status');
        const scheduledAtField = document.getElementById('scheduledAtField');
        const scheduledAtInput = document.getElementById('publishedAt');
        const slugInput = document.getElementById('slug');
        const newPageButton = document.getElementById('new-page-button');
        const mediaModal = document.getElementById('media-picker-modal');
        const openMediaButton = document.getElementById('open-media-picker');
        const closeMediaButton = document.getElementById('close-media-picker');
        const thumbnailInput = document.getElementById('thumbnailUrl');

        if (openMediaButton && mediaModal) {
            openMediaButton.addEventListener('click', function () {
                mediaModal.style.display = 'flex';
            });
        }

        if (closeMediaButton && mediaModal) {
            closeMediaButton.addEventListener('click', function () {
                mediaModal.style.display = 'none';
            });
        }

        document.querySelectorAll('[data-media-url]').forEach(function (button) {
            button.addEventListener('click', function () {
                const url = button.getAttribute('data-media-url');
                if (url && thumbnailInput) {
                    thumbnailInput.value = url;
                    if (mediaModal) {
                        mediaModal.style.display = 'none';
                    }
                }
            });
        });

        if (!form || !statusSelect || !scheduledAtField || !scheduledAtInput) {
            return;
        }

        const normalizeSlug = function (value) {
            return (value || '')
                .trim()
                .toLowerCase()
                .replace(/[^a-z0-9가-힣]+/g, '-')
                .replace(/^-+|-+$/g, '')
                .replace(/-+/g, '-');
        };

        const checkDuplicateSlug = function (event) {
            const inputValue = slugInput ? slugInput.value : '';
            const normalized = normalizeSlug(inputValue);

            if (!normalized) {
                return;
            }

            const currentId = Number(form.elements.id?.value || 0) || null;
            const duplicateRow = Array.from(
                document.querySelectorAll('.table tbody tr[data-slug]')
            ).find(function (row) {
                const rowSlug = normalizeSlug(row.dataset.slug || '');
                const rowId = Number(row.dataset.id || 0) || null;
                return rowSlug === normalized && rowId !== currentId;
            });

            if (duplicateRow) {
                event.preventDefault();
                alert('이미 사용 중인 slug입니다. 다른 slug를 입력해주세요.');
                if (slugInput) {
                    slugInput.focus();
                    slugInput.select();
                }
                return false;
            }
        };

        form.addEventListener('submit', checkDuplicateSlug);

        let editor = null;

        const toDatetimeLocalValue = function (date) {
            const offset = date.getTimezoneOffset();
            const localDate = new Date(date.getTime() - offset * 60000);

            return localDate.toISOString().slice(0, 16);
        };

        const syncScheduledField = function () {
            const isScheduled = statusSelect.value === 'SCHEDULED';

            scheduledAtField.hidden = !isScheduled;
            scheduledAtInput.required = isScheduled;

            if (isScheduled && !scheduledAtInput.value) {
                scheduledAtInput.value =
                    form.dataset.initialPublishedAt ||
                    toDatetimeLocalValue(new Date());
            }
        };

        /*
         * 삭제 확인
         */
        document.querySelectorAll('.delete-button').forEach(function (btn) {
            btn.addEventListener('click', function (e) {
                if (!confirm('정말 삭제하시겠습니까?')) {
                    e.preventDefault();
                }
            });
        });

        /*
         * 상태 변경
         */
        statusSelect.addEventListener('change', syncScheduledField);

        /*
         * 새 페이지 초기화
         */
        if (newPageButton) {
            newPageButton.addEventListener('click', function () {
                form.elements.id.value = '';
                form.elements.title.value = '';
                form.elements.slug.value = '';
                form.elements.author.value =
                    form.dataset.defaultAuthor || '';
                form.elements.sortOrder.value =
                    form.dataset.defaultSortOrder || '';
                form.elements.status.value = 'DRAFT';
                form.elements.parentId.value = '';
                form.elements.publishedAt.value = '';
                form.elements.summary.value = '';

                /*
                 * CKEditor 내용 초기화
                 */
                if (editor) {
                    editor.setData('');
                } else {
                    form.elements.content.value = '';
                }

                syncScheduledField();
            });
        }

        /*
         * 최초 상태 동기화
         */
        syncScheduledField();

        const contentElement = document.getElementById('content');

        if (contentElement) {
            ClassicEditor
                .create(contentElement)
                .then(function (createdEditor) {
                    editor = createdEditor;
                })
                .catch(function (error) {
                    console.error('CKEditor 초기화 실패:', error);
                });
        }
    })();
</script>

<script>
    var managedSiteForm = document.getElementById("managed-site-form");
    document.getElementById("managed-site").addEventListener("change", function (event) {
        managedSiteForm.action = event.target.value;
        managedSiteForm.submit();
    });

    document.querySelectorAll(".menu-group-toggle").forEach(function (toggle) {
        toggle.addEventListener("click", function () {
            var expanded = toggle.getAttribute("aria-expanded") === "true";
            var submenu = document.getElementById(toggle.getAttribute("aria-controls"));

            toggle.setAttribute("aria-expanded", String(!expanded));
            submenu.hidden = expanded;
        });
    });
</script>

</body>
</html>