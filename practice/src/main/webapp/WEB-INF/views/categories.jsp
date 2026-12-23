<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>카테고리 관리</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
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

        .category-summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
            gap: 16px;
            margin-bottom: 20px;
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
            color: var(--muted);
            font-size: 12px;
        }

        .category-layout {
            display: grid;
            grid-template-columns: minmax(260px, 0.8fr) minmax(0, 2fr);
            gap: 16px;
            align-items: start;
        }

        .panel-title {
            margin: 0;
            font-size: 18px;
        }

        .panel-description {
            margin: 6px 0 18px;
            color: var(--muted);
            font-size: 13px;
            line-height: 1.5;
        }

        .category-form {
            display: grid;
            gap: 14px;
        }

        .field-label {
            display: block;
            margin-bottom: 6px;
            font-size: 13px;
            font-weight: 600;
        }

        .category-form input,
        .category-form select,
        .category-form textarea {
            width: 100%;
            min-height: 40px;
            padding: 10px 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--text);
            font: inherit;
            font-size: 13px;
        }

        .category-form textarea {
            min-height: 96px;
            resize: vertical;
        }

        .field-hint {
            display: block;
            margin-top: 5px;
            color: var(--muted);
            font-size: 12px;
            line-height: 1.5;
        }

        .category-list-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 16px;
        }

        .table-wrap {
            overflow-x: auto;
            border: 1px solid var(--border);
            border-radius: 10px;
        }

        .table {
            width: 100%;
            border-collapse: collapse;
            font-size: 14px;
        }

        .table th,
        .table td {
            padding: 13px 12px;
            border-bottom: 1px solid var(--border);
            text-align: left;
            vertical-align: middle;
        }

        .table th {
            background: #fafafa;
            color: var(--muted);
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .table tbody tr:last-child td {
            border-bottom: 0;
        }

        .category-name {
            font-weight: 700;
        }

        .category-slug,
        .category-description {
            display: block;
            margin-top: 4px;
            color: var(--muted);
            font-size: 12px;
        }

        .category-actions {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .category-edit {
            min-width: 230px;
        }

        .category-edit summary {
            color: var(--accent);
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
        }

        .category-edit .category-form {
            margin-top: 12px;
        }

        .empty-state {
            margin: 14px 0 0;
            color: var(--muted);
            font-size: 12px;
        }

        .form-notice {
            padding: 11px 12px;
            border: 1px solid rgba(0, 163, 42, 0.2);
            border-radius: 8px;
            background: rgba(0, 163, 42, 0.08);
            color: var(--success);
            font-size: 13px;
        }

        .form-notice.error {
            border-color: rgba(214, 54, 56, 0.2);
            background: rgba(214, 54, 56, 0.08);
            color: var(--danger);
        }

        @media (max-width: 1100px) {
            .layout {
                grid-template-columns: 1fr;
            }

            .sidebar {
                padding-bottom: 8px;
            }

            .category-layout {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 720px) {
            .content {
                padding: 16px;
            }

            .topbar,
            .category-list-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .category-summary {
                grid-template-columns: 1fr;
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
                    <li><a class="menu-leaf active" href="${pageContext.request.contextPath}/categories" aria-current="page">카테고리</a></li>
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
                <h2 class="page-title">카테고리 관리</h2>
                <p class="page-desc">게시글을 주제별로 분류하는 카테고리를 관리합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${pageContext.request.contextPath}/main">대시보드로 이동</a>
            </div>
        </div>

        <section class="category-summary" aria-label="카테고리 요약">
            <div class="card">
                <p class="stat-label">전체 카테고리</p>
                <p class="stat-value">${fn:length(categories)}</p>
                <p class="stat-note">등록된 카테고리 수</p>
            </div>
        </section>

        <section class="category-layout">
            <div class="card">
                <h3 class="panel-title">새 카테고리 추가</h3>
                <p class="panel-description">새 카테고리를 등록합니다.</p>
                <c:if test="${not empty categorySuccess}">
                    <p class="form-notice" role="status"><c:out value="${categorySuccess}"/></p>
                </c:if>
                <c:if test="${not empty categoryError}">
                    <p class="form-notice error" role="alert"><c:out value="${categoryError}"/></p>
                </c:if>
                <form class="category-form" method="post" action="${pageContext.request.contextPath}/categories">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <label>
                        <span class="field-label">이름</span>
                        <input type="text" name="name" maxlength="100" required
                               value="${fn:escapeXml(categoryForm.name)}" placeholder="카테고리 이름">
                    </label>
                    <label>
                        <span class="field-label">슬러그</span>
                        <input type="text" name="slug" maxlength="100" pattern="[a-z0-9]+(-[a-z0-9]+)*" required
                               value="${fn:escapeXml(categoryForm.slug)}" placeholder="예: news-and-notice">
                        <span class="field-hint">URL에 사용되는 영문 이름입니다.</span>
                    </label>
                    <label>
                        <span class="field-label">상위 카테고리</span>
                        <select name="parentId">
                            <option value="">없음</option>
                            <c:forEach var="parentCategory" items="${parentCategories}">
                                <c:choose>
                                    <c:when test="${categoryForm.parentId == parentCategory.id}">
                                        <option value="${parentCategory.id}" selected><c:out value="${parentCategory.name}"/></option>
                                    </c:when>
                                    <c:otherwise>
                                        <option value="${parentCategory.id}"><c:out value="${parentCategory.name}"/></option>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </select>
                    </label>
                    <label>
                        <span class="field-label">설명</span>
                        <textarea name="description" placeholder="카테고리 설명을 입력하세요."><c:out value="${categoryForm.description}"/></textarea>
                    </label>
                    <button class="button primary" type="submit">카테고리 추가</button>
                </form>
            </div>

            <div class="card">
                <div class="category-list-header">
                    <div>
                        <h3 class="panel-title">카테고리 목록</h3>
                        <p class="panel-description">등록된 카테고리의 이름과 상위 카테고리, 설명을 확인합니다.</p>
                    </div>
                </div>
                <c:if test="${not empty categoryManageSuccess}">
                    <p class="form-notice" role="status"><c:out value="${categoryManageSuccess}"/></p>
                </c:if>
                <c:if test="${not empty categoryManageError}">
                    <p class="form-notice error" role="alert"><c:out value="${categoryManageError}"/></p>
                </c:if>

                <div class="table-wrap">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>이름</th>
                            <th>상위 카테고리</th>
                            <th>설명</th>
                            <th>관리</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:choose>
                            <c:when test="${not empty categories}">
                                <c:forEach var="category" items="${categories}">
                                    <tr>
                                        <td>
                                            <span class="category-name"><c:out value="${category.name}"/></span>
                                            <span class="category-slug"><c:out value="${category.slug}"/></span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty category.parentName}"><c:out value="${category.parentName}"/></c:when>
                                                <c:otherwise>-</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty category.description}"><c:out value="${category.description}"/></c:when>
                                                <c:otherwise>-</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="category-actions">
                                                <details class="category-edit">
                                                    <summary>수정</summary>
                                                    <form class="category-form" method="post"
                                                          action="${pageContext.request.contextPath}/categories/${category.id}">
                                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                        <label>
                                                            <span class="field-label">이름</span>
                                                            <input type="text" name="name" maxlength="100" required
                                                                   value="${fn:escapeXml(category.name)}">
                                                        </label>
                                                        <label>
                                                            <span class="field-label">슬러그</span>
                                                            <input type="text" name="slug" maxlength="100"
                                                                   pattern="[a-z0-9]+(-[a-z0-9]+)*" required
                                                                   value="${fn:escapeXml(category.slug)}">
                                                        </label>
                                                        <label>
                                                            <span class="field-label">상위 카테고리</span>
                                                            <select name="parentId">
                                                                <option value="">없음</option>
                                                                <c:forEach var="parentCategory" items="${parentCategories}">
                                                                    <c:if test="${parentCategory.id != category.id}">
                                                                        <c:choose>
                                                                            <c:when test="${parentCategory.id == category.parentId}">
                                                                                <option value="${parentCategory.id}" selected><c:out value="${parentCategory.name}"/></option>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <option value="${parentCategory.id}"><c:out value="${parentCategory.name}"/></option>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </c:if>
                                                                </c:forEach>
                                                            </select>
                                                        </label>
                                                        <label>
                                                            <span class="field-label">설명</span>
                                                            <textarea name="description"><c:out value="${category.description}"/></textarea>
                                                        </label>
                                                        <button class="button primary" type="submit">변경사항 저장</button>
                                                    </form>
                                                </details>
                                                <form method="post"
                                                      action="${pageContext.request.contextPath}/categories/${category.id}/delete"
                                                      onsubmit="return confirm('이 카테고리를 삭제하시겠습니까? 하위 카테고리는 상위 카테고리 없이 유지됩니다.');">
                                                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                                    <button class="button" type="submit">삭제</button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="4" class="empty-state">등록된 카테고리가 없습니다.</td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </section>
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
