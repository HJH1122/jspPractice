<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>콘텐츠 통계</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
        .menu-group-toggle {
            display: flex;
            width: 100%;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            border: 0;
            border-left: 4px solid transparent;
            background: transparent;
            color: rgba(255,255,255,.82);
            font: inherit;
            font-size: 14px;
            text-align: left;
            cursor: pointer;
        }
        .menu-group-toggle:hover,
        .menu-group-toggle[aria-expanded="true"] { color: #fff; }
        .menu-chevron {
            width: 8px;
            height: 8px;
            border-right: 1px solid currentColor;
            border-bottom: 1px solid currentColor;
            transform: rotate(45deg);
        }
        .menu-group-toggle[aria-expanded="true"] .menu-chevron { transform: rotate(225deg); }
        .menu-submenu { list-style: none; margin: 4px 0 8px; padding: 0; }
        .menu-submenu[hidden] { display: none; }
        .menu-leaf {
            display: block;
            margin: 2px 10px 2px 20px;
            padding: 10px 14px;
            border-radius: 6px;
            color: rgba(255,255,255,.76);
            font-size: 13px;
        }
        .menu-leaf:hover { background: rgba(255,255,255,.06); color: #fff; }
        .menu-leaf.active { background: var(--accent); color: #fff; }

        .content-statistics-toolbar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 10px;
            margin-bottom: 16px;
        }
        .filter-label {
            color: var(--muted);
            font-size: 13px;
        }
        .filter-select {
            min-width: 140px;
            height: 38px;
            padding: 0 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #f7f8f9;
            color: var(--muted);
            font: inherit;
        }
        .ui-only-note {
            margin-left: auto;
            color: var(--muted);
            font-size: 12px;
        }
        .filter-note {
            flex-basis: 100%;
            color: var(--muted);
            font-size: 12px;
        }
        .content-summary {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 16px;
        }
        .summary-card,
        .panel-card {
            background: #fff;
            border: 1px solid var(--border);
            border-radius: 12px;
        }
        .summary-card { min-height: 124px; padding: 18px 20px; }
        .summary-label { color: var(--muted); font-size: 13px; }
        .summary-value { margin: 14px 0 6px; font-size: 28px; line-height: 1; font-weight: 750; }
        .summary-help { color: var(--muted); font-size: 12px; }
        .comparison-note { margin-top: 8px; font-size: 12px; font-weight: 600; }
        .trend-up { color: var(--success); }
        .trend-down { color: var(--danger); }
        .trend-neutral { color: var(--muted); }
        .content-panel-grid {
            display: grid;
            grid-template-columns: minmax(0, 1.4fr) minmax(280px, 1fr);
            gap: 16px;
            margin-bottom: 16px;
        }
        .panel-card { padding: 20px; }
        .panel-heading {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 12px;
        }
        .panel-heading h3 { margin: 0; font-size: 16px; }
        .panel-heading p { margin: 6px 0 0; color: var(--muted); font-size: 12px; }
        .chart-legend {
            display: flex;
            align-items: center;
            gap: 6px;
            color: var(--muted);
            font-size: 11px;
            white-space: nowrap;
        }
        .legend-dot {
            width: 9px;
            height: 9px;
            border-radius: 50%;
            background: var(--accent);
        }
        .empty-state {
            min-height: 220px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            gap: 8px;
            color: var(--muted);
            text-align: center;
        }
        .empty-state strong { color: #4b5563; font-size: 14px; }
        .empty-state span { font-size: 12px; }
        .empty-icon {
            width: 42px;
            height: 42px;
            display: grid;
            place-items: center;
            margin-bottom: 4px;
            border-radius: 12px;
            background: var(--accent-soft);
            color: var(--accent);
            font-size: 20px;
        }
        .content-table-wrap { overflow-x: auto; }
        .content-table { width: 100%; margin-top: 16px; border-collapse: collapse; }
        .popular-table-toolbar,
        .table-pagination {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 8px;
        }
        .popular-table-toolbar { justify-content: space-between; margin-top: 18px; }
        .popular-table-sort,
        .table-pagination-form { display: flex; align-items: center; gap: 8px; }
        .table-pagination { justify-content: flex-end; margin-top: 16px; }
        .table-pagination-status,
        .table-result-count { color: var(--muted); font-size: 12px; }
        .table-pagination .button[disabled] { opacity: .5; cursor: not-allowed; }
        .content-table th,
        .content-table td {
            padding: 12px 10px;
            border-bottom: 1px solid var(--border);
            text-align: left;
            font-size: 13px;
        }
        .content-table th { color: var(--muted); font-weight: 600; }
        .content-table td { color: #6b7280; }
        .daily-chart {
            height: 190px;
            display: flex;
            align-items: flex-end;
            gap: 5px;
            margin-top: 20px;
            padding-bottom: 28px;
            border-bottom: 1px solid var(--border);
        }
        .daily-chart-item {
            position: relative;
            height: 100%;
            min-width: 0;
            flex: 1;
            display: flex;
            justify-content: flex-end;
            align-items: flex-end;
            gap: 2px;
        }
        .daily-bar {
            width: min(42%, 15px);
            min-height: 0;
            border-radius: 4px 4px 0 0;
            background: linear-gradient(180deg, #2271b1, #72a8d2);
        }
        .previous-daily-bar {
            background: #c6ccd2;
        }
        .daily-label {
            position: absolute;
            bottom: -22px;
            left: 50%;
            transform: translateX(-50%);
            color: var(--muted);
            font-size: 10px;
            white-space: nowrap;
        }
        .content-type-list { display: grid; gap: 18px; margin-top: 22px; }
        .content-type-row { display: grid; grid-template-columns: 76px 1fr 32px; align-items: center; gap: 10px; }
        .content-type-name,
        .content-type-value { color: var(--muted); font-size: 12px; }
        .content-type-track { height: 8px; overflow: hidden; border-radius: 999px; background: #edf0f2; }
        .content-type-track span { display: block; width: 0; height: 100%; background: var(--accent); }
        .content-type-value { text-align: right; }
        @media (max-width: 1100px) {
            .content-summary { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .content-panel-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 720px) {
            .content-summary { grid-template-columns: 1fr; }
            .topbar { align-items: flex-start; }
            .ui-only-note { width: 100%; margin-left: 0; }
        }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${pageContext.request.contextPath}/main" style="color:inherit;text-decoration:none;">CMS 관리자</a></h1>
            <p class="brand-subtitle">WordPress 스타일 관리 화면</p>
        </div>
        <nav class="menu" aria-label="관리 메뉴">
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-content"><span>콘텐츠</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-content" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/pages">페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/posts">게시글</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/categories">카테고리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/tags">태그</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/comments">댓글</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-media"><span>미디어</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-media" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media">미디어 라이브러리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media/files">파일 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-site"><span>사이트</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-site" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/management">사이트 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/main-page">메인 페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/menu">메뉴 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/banner">배너 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/popup">팝업 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-statistics"><span>통계</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-statistics">
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/statistics/visitors">방문자 통계</a></li>
                    <li><a class="menu-leaf active" href="${pageContext.request.contextPath}/statistics/content" aria-current="page">콘텐츠 통계</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-settings"><span>설정</span><span class="menu-chevron"></span></button>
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
                <h2 class="page-title">콘텐츠 통계</h2>
                <p class="page-desc">페이지와 게시글의 조회 현황을 확인합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${pageContext.request.contextPath}/main">대시보드</a>
            </div>
        </div>

        <form class="content-statistics-toolbar" aria-label="통계 필터" method="post"
              action="${pageContext.request.contextPath}/statistics/content/filter">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
            <label class="filter-label" for="contentDays">조회 기간</label>
            <select class="filter-select" id="contentDays" name="days">
                <option value="7" <c:if test="${selectedContentDays == 7}">selected</c:if>>최근 7일</option>
                <option value="30" <c:if test="${selectedContentDays == 30}">selected</c:if>>최근 30일</option>
                <option value="90" <c:if test="${selectedContentDays == 90}">selected</c:if>>최근 90일</option>
            </select>
            <label class="filter-label" for="contentType">콘텐츠 유형</label>
            <select class="filter-select" id="contentType" name="contentType">
                <option value="ALL" <c:if test="${selectedContentType == 'ALL'}">selected</c:if>>전체 콘텐츠</option>
                <option value="PAGE" <c:if test="${selectedContentType == 'PAGE'}">selected</c:if>>페이지</option>
                <option value="POST" <c:if test="${selectedContentType == 'POST'}">selected</c:if>>게시글</option>
            </select>
            <label class="filter-label" for="contentCategory">카테고리</label>
            <select class="filter-select" id="contentCategory" name="categoryId">
                <option value="">전체 카테고리</option>
                <c:forEach items="${contentCategories}" var="category">
                    <option value="${category.id}" <c:if test="${selectedContentCategoryId == category.id}">selected</c:if>>
                        <c:out value="${category.name}"/>
                    </option>
                </c:forEach>
            </select>
            <label class="filter-label" for="contentTag">태그</label>
            <select class="filter-select" id="contentTag" name="tagId">
                <option value="">전체 태그</option>
                <c:forEach items="${contentTags}" var="tag">
                    <option value="${tag.id}" <c:if test="${selectedContentTagId == tag.id}">selected</c:if>>
                        <c:out value="${tag.name}"/>
                    </option>
                </c:forEach>
            </select>
            <button class="button" type="submit">적용</button>
            <span class="ui-only-note"><c:out value="${contentReport.dateRange}"/> 기준</span>
            <span class="filter-note">카테고리·태그를 선택하면 해당 조건에 맞는 게시글 조회만 집계합니다. 두 조건을 함께 선택하면 모두 만족하는 게시글을 조회합니다.</span>
            <c:if test="${not empty contentFilterNotice}">
                <span class="filter-note"><c:out value="${contentFilterNotice}"/></span>
            </c:if>
        </form>

        <section class="content-summary" aria-label="콘텐츠 통계 요약">
            <article class="summary-card">
                <div class="summary-label">콘텐츠 조회수</div>
                <p class="summary-value"><fmt:formatNumber value="${contentReport.summary.totalViews}" pattern="#,##0"/></p>
                <div class="summary-help">선택 기간 전체 조회</div>
                <div class="comparison-note ${contentReport.totalViewsComparison.trendCssClass}">
                    <c:out value="${contentReport.totalViewsComparison.changeLabel}"/>
                    <c:if test="${contentReport.totalViewsComparison.difference > 0}">(+<fmt:formatNumber value="${contentReport.totalViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                    <c:if test="${contentReport.totalViewsComparison.difference < 0}">(<fmt:formatNumber value="${contentReport.totalViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                </div>
            </article>
            <article class="summary-card">
                <div class="summary-label">페이지 조회수</div>
                <p class="summary-value"><fmt:formatNumber value="${contentReport.summary.pageViews}" pattern="#,##0"/></p>
                <div class="summary-help">메인 페이지 및 발행 페이지 조회</div>
                <div class="comparison-note ${contentReport.pageViewsComparison.trendCssClass}">
                    <c:out value="${contentReport.pageViewsComparison.changeLabel}"/>
                    <c:if test="${contentReport.pageViewsComparison.difference > 0}">(+<fmt:formatNumber value="${contentReport.pageViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                    <c:if test="${contentReport.pageViewsComparison.difference < 0}">(<fmt:formatNumber value="${contentReport.pageViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                </div>
            </article>
            <article class="summary-card">
                <div class="summary-label">게시글 조회수</div>
                <p class="summary-value"><fmt:formatNumber value="${contentReport.summary.postViews}" pattern="#,##0"/></p>
                <div class="summary-help">발행 게시글 조회</div>
                <div class="comparison-note ${contentReport.postViewsComparison.trendCssClass}">
                    <c:out value="${contentReport.postViewsComparison.changeLabel}"/>
                    <c:if test="${contentReport.postViewsComparison.difference > 0}">(+<fmt:formatNumber value="${contentReport.postViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                    <c:if test="${contentReport.postViewsComparison.difference < 0}">(<fmt:formatNumber value="${contentReport.postViewsComparison.difference}" pattern="#,##0"/>)</c:if>
                </div>
            </article>
            <article class="summary-card">
                <div class="summary-label">조회된 콘텐츠</div>
                <p class="summary-value"><fmt:formatNumber value="${contentReport.summary.viewedContentCount}" pattern="#,##0"/></p>
                <div class="summary-help">기간 내 조회가 발생한 콘텐츠</div>
                <div class="comparison-note ${contentReport.viewedContentCountComparison.trendCssClass}">
                    <c:out value="${contentReport.viewedContentCountComparison.changeLabel}"/>
                    <c:if test="${contentReport.viewedContentCountComparison.difference > 0}">(+<fmt:formatNumber value="${contentReport.viewedContentCountComparison.difference}" pattern="#,##0"/>)</c:if>
                    <c:if test="${contentReport.viewedContentCountComparison.difference < 0}">(<fmt:formatNumber value="${contentReport.viewedContentCountComparison.difference}" pattern="#,##0"/>)</c:if>
                </div>
            </article>
        </section>

        <section class="content-panel-grid" aria-label="콘텐츠 조회 분석">
            <div class="panel-card">
                <div class="panel-heading">
                    <div>
                        <h3>콘텐츠 조회 추이 비교</h3>
                        <p>현재 <c:out value="${contentReport.dateRange}"/> · 이전 <c:out value="${contentReport.previousDateRange}"/></p>
                    </div>
                    <div class="chart-legend">
                        <span class="legend-dot"></span><span>현재 기간</span>
                        <span class="legend-dot" style="background:#c6ccd2;"></span><span>이전 기간</span>
                    </div>
                </div>
                <c:choose>
                    <c:when test="${contentReport.summary.totalViews == 0 and contentReport.previousSummary.totalViews == 0}">
                        <div class="empty-state">
                            <div class="empty-icon" aria-hidden="true">▥</div>
                            <strong>선택한 조건의 조회 데이터가 없습니다.</strong>
                            <span>기간 또는 콘텐츠 유형을 변경해 확인하세요.</span>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="daily-chart" aria-label="일별 콘텐츠 조회수">
                            <c:forEach items="${contentReport.dailyStats}" var="item" varStatus="status">
                                <div class="daily-chart-item" title="현재 <c:out value='${item.label}'/>: <c:out value='${item.pageViews}'/>회 / 이전 <c:out value='${item.previousDateLabel}'/>: <c:out value='${item.previousPageViews}'/>회">
                                    <span class="daily-bar" style="height:<c:out value='${item.percentage}'/>%;"></span>
                                    <span class="daily-bar previous-daily-bar" style="height:<c:out value='${item.previousPercentage}'/>%;"></span>
                                    <c:if test="${selectedContentDays != 90 || status.index % 10 == 0 || status.last}">
                                        <span class="daily-label"><c:out value="${item.label}"/></span>
                                    </c:if>
                                </div>
                            </c:forEach>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
            <div class="panel-card">
                <div class="panel-heading">
                    <div><h3>콘텐츠 유형별 조회</h3><p>페이지와 게시글 조회 비중</p></div>
                </div>
                <div class="content-type-list" aria-label="콘텐츠 유형별 조회 현황">
                    <div class="content-type-row">
                        <span class="content-type-name">페이지</span>
                        <div class="content-type-track" aria-hidden="true"><span style="width:<c:out value='${contentReport.summary.pagePercentage}'/>%;"></span></div>
                        <span class="content-type-value"><fmt:formatNumber value="${contentReport.summary.pagePercentage}" maxFractionDigits="1"/>%</span>
                    </div>
                    <div class="content-type-row">
                        <span class="content-type-name">게시글</span>
                        <div class="content-type-track" aria-hidden="true"><span style="width:<c:out value='${contentReport.summary.postPercentage}'/>%;"></span></div>
                        <span class="content-type-value"><fmt:formatNumber value="${contentReport.summary.postPercentage}" maxFractionDigits="1"/>%</span>
                    </div>
                </div>
            </div>
        </section>

        <section class="panel-card" aria-label="인기 콘텐츠">
            <div class="panel-heading">
                <div><h3>인기 콘텐츠</h3><p>선택한 기간과 조건에 맞는 페이지 및 게시글</p></div>
            </div>
            <div class="popular-table-toolbar">
                <span class="table-result-count">
                    총 <fmt:formatNumber value="${contentReport.popularContentCount}" pattern="#,##0"/>개
                </span>
                <form class="popular-table-sort" method="post"
                      action="${pageContext.request.contextPath}/statistics/content/table">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <input type="hidden" name="page" value="1">
                    <label class="filter-label" for="popularSortBy">정렬</label>
                    <select class="filter-select" id="popularSortBy" name="sortBy">
                        <option value="views" <c:if test="${contentReport.sortBy == 'views'}">selected</c:if>>조회수</option>
                        <option value="title" <c:if test="${contentReport.sortBy == 'title'}">selected</c:if>>제목</option>
                        <option value="type" <c:if test="${contentReport.sortBy == 'type'}">selected</c:if>>유형</option>
                        <option value="publishedAt" <c:if test="${contentReport.sortBy == 'publishedAt'}">selected</c:if>>발행일</option>
                    </select>
                    <select class="filter-select" name="sortDirection" aria-label="정렬 방향">
                        <option value="desc" <c:if test="${contentReport.sortDirection == 'desc'}">selected</c:if>>내림차순</option>
                        <option value="asc" <c:if test="${contentReport.sortDirection == 'asc'}">selected</c:if>>오름차순</option>
                    </select>
                    <button class="button" type="submit">정렬 적용</button>
                </form>
                <form method="post" action="${pageContext.request.contextPath}/statistics/content/export">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <button class="button" type="submit">CSV 내보내기</button>
                </form>
            </div>
            <div class="content-table-wrap">
                <table class="content-table">
                    <thead>
                    <tr><th>순위</th><th>콘텐츠 제목</th><th>유형</th><th>조회수</th><th>발행일</th></tr>
                    </thead>
                    <tbody>
                    <c:choose>
                        <c:when test="${empty contentReport.popularContents}">
                            <tr><td colspan="5" style="text-align:center;padding:32px 10px;">선택한 조건의 조회 데이터가 없습니다.</td></tr>
                        </c:when>
                        <c:otherwise>
                            <c:forEach items="${contentReport.popularContents}" var="item" varStatus="status">
                                <tr>
                                    <td><c:out value="${(contentReport.currentPage - 1) * popularPageSize + status.count}"/></td>
                                    <td><c:out value="${item.title}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.contentType == 'PAGE'}">페이지</c:when>
                                            <c:otherwise>게시글</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><fmt:formatNumber value="${item.pageViews}" pattern="#,##0"/></td>
                                    <td><c:out value="${item.publishedAt}"/></td>
                                </tr>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                    </tbody>
                </table>
            </div>
            <c:if test="${contentReport.totalPages > 1}">
                <div class="table-pagination" aria-label="인기 콘텐츠 페이지 이동">
                    <form class="table-pagination-form" method="post"
                          action="${pageContext.request.contextPath}/statistics/content/table">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <input type="hidden" name="page" value="1">
                        <input type="hidden" name="sortBy" value="${contentReport.sortBy}">
                        <input type="hidden" name="sortDirection" value="${contentReport.sortDirection}">
                        <button class="button" type="submit" <c:if test="${contentReport.currentPage == 1}">disabled</c:if>>처음</button>
                    </form>
                    <form class="table-pagination-form" method="post"
                          action="${pageContext.request.contextPath}/statistics/content/table">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <input type="hidden" name="page" value="${contentReport.currentPage - 1}">
                        <input type="hidden" name="sortBy" value="${contentReport.sortBy}">
                        <input type="hidden" name="sortDirection" value="${contentReport.sortDirection}">
                        <button class="button" type="submit" <c:if test="${contentReport.currentPage == 1}">disabled</c:if>>이전</button>
                    </form>
                    <span class="table-pagination-status">
                        <fmt:formatNumber value="${contentReport.currentPage}" pattern="#,##0"/> /
                        <fmt:formatNumber value="${contentReport.totalPages}" pattern="#,##0"/>
                    </span>
                    <form class="table-pagination-form" method="post"
                          action="${pageContext.request.contextPath}/statistics/content/table">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <input type="hidden" name="page" value="${contentReport.currentPage + 1}">
                        <input type="hidden" name="sortBy" value="${contentReport.sortBy}">
                        <input type="hidden" name="sortDirection" value="${contentReport.sortDirection}">
                        <button class="button" type="submit" <c:if test="${contentReport.currentPage == contentReport.totalPages}">disabled</c:if>>다음</button>
                    </form>
                    <form class="table-pagination-form" method="post"
                          action="${pageContext.request.contextPath}/statistics/content/table">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <input type="hidden" name="page" value="${contentReport.totalPages}">
                        <input type="hidden" name="sortBy" value="${contentReport.sortBy}">
                        <input type="hidden" name="sortDirection" value="${contentReport.sortDirection}">
                        <button class="button" type="submit" <c:if test="${contentReport.currentPage == contentReport.totalPages}">disabled</c:if>>마지막</button>
                    </form>
                </div>
            </c:if>
        </section>
    </main>
</div>

<script>
    document.querySelectorAll(".menu-group-toggle").forEach(function (toggle) {
        toggle.addEventListener("click", function () {
            var submenu = document.getElementById(toggle.getAttribute("aria-controls"));
            var expanded = toggle.getAttribute("aria-expanded") === "true";
            toggle.setAttribute("aria-expanded", String(!expanded));
            submenu.hidden = expanded;
        });
    });
</script>
</body>
</html>
