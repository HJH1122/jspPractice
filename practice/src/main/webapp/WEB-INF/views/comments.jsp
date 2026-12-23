<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>댓글 관리</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
        .stats {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 24px;
        }

        .card {
            background: var(--panel);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.03);
        }

        .stat-label {
            margin: 0 0 10px;
            color: var(--muted);
            font-size: 13px;
        }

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
            margin-bottom: 16px;
        }

        .filters input,
        .filters select {
            min-width: 170px;
            flex: 1;
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 11px 12px;
            font-size: 14px;
            background: #fff;
            color: var(--text);
        }

        .filter-actions {
            display: flex;
            gap: 10px;
            margin-left: auto;
        }

        .table-wrap {
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 12px;
            background: #fff;
        }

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

        .comment-text {
            max-width: 420px;
            line-height: 1.6;
            color: var(--text);
        }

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

        .badge.neutral {
            background: rgba(100, 105, 112, 0.12);
            color: var(--muted);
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

        .mini-button.danger {
            color: var(--danger);
        }

        .row-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .row-actions form {
            display: inline-block;
        }

        .bulk-actions {
            display: flex;
            gap: 10px;
            align-items: center;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .report-pill {
            display: inline-flex;
            align-items: center;
            height: 24px;
            padding: 0 8px;
            border-radius: 999px;
            background: rgba(214, 54, 56, 0.12);
            color: var(--danger);
            font-size: 11px;
            font-weight: 700;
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

        @media (max-width: 1100px) {
            .layout,
            .stats {
                grid-template-columns: 1fr;
            }

            .sidebar {
                padding-bottom: 8px;
            }
        }
    </style>
</head>
<body>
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
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/pages">페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/posts">게시글</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/categories">카테고리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/tags">태그</a></li>
                    <li><a class="menu-leaf active" href="${pageContext.request.contextPath}/comments" aria-current="page">댓글</a></li>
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
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/main-page">메인 페이지</a></li>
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
                <h2 class="page-title">댓글 관리</h2>
                <p class="page-desc">댓글 목록과 상태를 관리합니다.</p>
            </div>
        </div>

        <c:if test="${not empty message}">
            <div class="card" style="margin-bottom: 16px; border-color: rgba(0, 163, 42, 0.28); background: rgba(0, 163, 42, 0.04);">
                <p style="margin: 0; color: var(--success); font-weight: 700;">${message}</p>
            </div>
        </c:if>

        <section class="stats">
            <div class="card">
                <p class="stat-label">전체 댓글</p>
                <p class="stat-value">${totalCount}</p>
                <p class="stat-note">등록된 전체 댓글 수</p>
            </div>
            <div class="card">
                <p class="stat-label">승인 댓글</p>
                <p class="stat-value">${approvedCount}</p>
                <p class="stat-note">공개된 댓글 수</p>
            </div>
            <div class="card">
                <p class="stat-label">숨김 댓글</p>
                <p class="stat-value">${hiddenCount}</p>
                <p class="stat-note">관리자가 숨긴 댓글</p>
            </div>
            <div class="card">
                <p class="stat-label">신고 댓글</p>
                <p class="stat-value">${reportedCount}</p>
                <p class="stat-note">신고가 접수된 댓글 수</p>
            </div>
        </section>

        <section class="card">
            <div class="panel-header">
                <div>
                    <h3 class="section-title">댓글 목록</h3>
                    <p class="section-desc">댓글 상태를 확인하고 관리할 수 있습니다.</p>
                </div>
            </div>

            <form method="get" action="${pageContext.request.contextPath}/comments">
                <div class="filters">
                    <input type="text" name="keyword" value="${keyword}" placeholder="작성자, 내용, 게시글 검색">
                    <select name="status">
                        <option value="all" ${selectedStatus == 'all' ? 'selected' : ''}>전체 상태</option>
                        <option value="approved" ${selectedStatus == 'approved' ? 'selected' : ''}>승인됨</option>
                        <option value="hidden" ${selectedStatus == 'hidden' ? 'selected' : ''}>숨김</option>
                    </select>
                    <label style="display:flex; align-items:center; gap:6px; font-size:13px; color: var(--muted);">
                        <input type="checkbox" name="reportedOnly" value="true" ${reportedOnly ? 'checked' : ''}>
                        신고 댓글만 보기
                    </label>
                    <div class="filter-actions">
                        <button class="button primary" type="submit">검색</button>
                    </div>
                </div>
            </form>

            <div class="bulk-actions">
                <form id="bulkCommentForm" method="post" action="${pageContext.request.contextPath}/comments/bulk-status">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                    <button class="button" type="submit" name="status" value="approved">선택 승인</button>
                    <button class="button" type="submit" name="status" value="hidden">선택 숨김</button>
                    <button class="button danger" type="submit" formaction="${pageContext.request.contextPath}/comments/bulk-delete" onclick="return confirm('선택한 댓글을 삭제하시겠습니까?');">선택 삭제</button>
                </form>
            </div>
                <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th style="width: 4%;"><input type="checkbox" id="selectAllComments" /></th>
                            <th style="width: 8%;">ID</th>
                            <th style="width: 12%;">작성자</th>
                            <th style="width: 20%;">게시글</th>
                            <th style="width: 30%;">내용</th>
                            <th style="width: 10%;">상태</th>
                            <th style="width: 8%;">신고</th>
                            <th style="width: 12%;">일시</th>
                            <th style="width: 16%;">작업</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:choose>
                            <c:when test="${empty comments}">
                                <tr>
                                    <td colspan="9" style="text-align:center; padding:32px 12px; color: var(--muted);">
                                        등록된 댓글이 없습니다.
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${comments}" var="comment">
                                    <tr>
                                        <td><input type="checkbox" name="selectedIds" value="${comment.id}" class="comment-checkbox" form="bulkCommentForm" /></td>
                                        <td>#${comment.id}</td>
                                        <td><strong><c:out value="${comment.author}" /></strong></td>
                                        <td><c:out value="${comment.postTitle}" /></td>
                                        <td>
                                            <div class="comment-text">
                                                <c:out value="${comment.content}" />
                                            </div>
                                        </td>
                                        <td>
                                            <span class="badge ${comment.statusClass}">
                                                <c:out value="${comment.statusLabel}" />
                                            </span>
                                        </td>
                                        <td>
                                            <c:if test="${comment.reportCount > 0}">
                                                <span class="report-pill">${comment.reportCount}</span>
                                            </c:if>
                                        </td>
                                        <td><c:out value="${comment.createdAtDisplay}" /></td>
                                        <td>
                                            <div class="row-actions">
                                                <a class="mini-button" href="${pageContext.request.contextPath}/comments/${comment.id}">보기</a>
                                                <form method="post" action="${pageContext.request.contextPath}/comments/${comment.id}/status" onsubmit="return confirm('승인하시겠습니까?');">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                                    <input type="hidden" name="status" value="approved" />
                                                    <button class="mini-button" type="submit">승인</button>
                                                </form>
                                                <form method="post" action="${pageContext.request.contextPath}/comments/${comment.id}/status" onsubmit="return confirm('숨김 처리하시겠습니까?');">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                                    <input type="hidden" name="status" value="hidden" />
                                                    <button class="mini-button" type="submit">숨김</button>
                                                </form>
                                                <form method="post" action="${pageContext.request.contextPath}/comments/${comment.id}/delete" onsubmit="return confirm('이 댓글을 삭제하시겠습니까?');">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                                    <button class="mini-button danger" type="submit">삭제</button>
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
        </section>

        <script>
            document.addEventListener('DOMContentLoaded', function () {
                const selectAll = document.getElementById('selectAllComments');
                const checkboxes = document.querySelectorAll('.comment-checkbox');
                if (selectAll) {
                    selectAll.addEventListener('change', function () {
                        checkboxes.forEach(function (checkbox) {
                            checkbox.checked = selectAll.checked;
                        });
                    });
                }
            });
        </script>
    </main>
</div>
<script>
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
