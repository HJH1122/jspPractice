<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${currentSite.siteName}"/> 메뉴 미리보기</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            background: #f3f5f7;
            color: #202833;
            font-family: Arial, "Malgun Gothic", sans-serif;
        }
        header {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 18px 24px;
            background: #fff;
            border-bottom: 1px solid #dfe4ea;
        }
        h1 { margin: 0; font-size: 19px; }
        .header-actions { display: flex; flex-wrap: wrap; gap: 8px; }
        .button {
            display: inline-block;
            padding: 9px 13px;
            border: 1px solid #cbd2da;
            border-radius: 7px;
            background: #fff;
            color: #283342;
            font: inherit;
            text-decoration: none;
            cursor: pointer;
        }
        main { width: min(100% - 32px, 1100px); margin: 28px auto; }
        .notice {
            margin-bottom: 18px;
            padding: 12px 14px;
            border: 1px solid #c5d9ed;
            border-radius: 8px;
            background: #f0f6fc;
            color: #245780;
            font-size: 13px;
        }
        .preview-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18px; }
        .preview-card {
            min-width: 0;
            padding: 20px;
            border: 1px solid #dfe4ea;
            border-radius: 12px;
            background: #fff;
        }
        h2 { margin: 0 0 14px; font-size: 16px; }
        .menu-root-list, .menu-child-list { margin: 0; padding: 0; list-style: none; }
        .menu-root-list {
            display: flex;
            flex-wrap: wrap;
            align-items: flex-start;
            gap: 6px;
        }
        .menu-root-item { position: relative; }
        .menu-link, .menu-group-label {
            display: block;
            padding: 10px 12px;
            border-radius: 6px;
            color: #283342;
            font-size: 14px;
            text-decoration: none;
        }
        .menu-link:hover { background: #f0f3f6; }
        .menu-group-label { font-weight: 700; }
        .menu-child-list {
            min-width: 170px;
            margin: 2px 0 0 8px;
            padding-left: 8px;
            border-left: 2px solid #e6eaf0;
        }
        .menu-child-list .menu-link, .menu-child-list .menu-group-label {
            padding: 7px 9px;
            font-size: 13px;
        }
        .mobile-preview .menu-root-list { display: block; }
        .mobile-preview .menu-root-item + .menu-root-item { border-top: 1px solid #edf0f3; }
        .mobile-preview .menu-child-list { margin-bottom: 8px; }
        .empty-state { color: #6b7280; font-size: 13px; }
        @media (max-width: 720px) {
            .preview-grid { grid-template-columns: 1fr; }
            header { padding: 16px; }
        }
    </style>
</head>
<body>
<header>
    <h1><c:out value="${currentSite.siteName}"/> · 메뉴 미리보기</h1>
    <div class="header-actions">
        <a class="button" href="${pageContext.request.contextPath}${menuManagementUrl}">메뉴 설정으로 돌아가기</a>
        <button class="button" type="button" onclick="window.close()">창 닫기</button>
    </div>
</header>
<main>
    <div class="notice" role="note">현재 선택한 메뉴의 저장 전 설정을 임시로 반영했습니다. 이 화면에서는 메뉴가 저장되지 않습니다.</div>
    <div class="preview-grid">
        <section class="preview-card" aria-labelledby="pc-menu-title">
            <h2 id="pc-menu-title">PC LNB</h2>
            <c:set var="hasPcMenu" value="false"/>
            <ul class="menu-root-list">
                <c:forEach items="${previewMenus}" var="menuItem">
                    <c:if test="${empty menuItem.parentMenuId and menuItem.visible and menuItem.displayPc}">
                        <c:set var="hasPcMenu" value="true"/>
                        <li class="menu-root-item">
                            <c:choose>
                                <c:when test="${menuItem.menuType eq 'PAGE'}">
                                    <a class="menu-link" href="${pageContext.request.contextPath}/site/${currentSite.siteId}/page/${menuItem.pageId}">
                                        <c:out value="${menuItem.menuName}"/>
                                    </a>
                                </c:when>
                                <c:when test="${menuItem.menuType eq 'URL'}">
                                    <a class="menu-link" href="<c:out value='${menuItem.externalUrl}'/>"
                                       <c:if test="${menuItem.openNewWindow}">target="_blank" rel="noopener noreferrer"</c:if>>
                                        <c:out value="${menuItem.menuName}"/>
                                    </a>
                                </c:when>
                                <c:otherwise><span class="menu-group-label"><c:out value="${menuItem.menuName}"/></span></c:otherwise>
                            </c:choose>
                            <ul class="menu-child-list">
                                <c:forEach items="${previewMenus}" var="childMenu">
                                    <c:if test="${childMenu.parentMenuId eq menuItem.menuId and childMenu.visible and childMenu.displayPc}">
                                        <li>
                                            <c:choose>
                                                <c:when test="${childMenu.menuType eq 'PAGE'}">
                                                    <a class="menu-link" href="${pageContext.request.contextPath}/site/${currentSite.siteId}/page/${childMenu.pageId}">
                                                        <c:out value="${childMenu.menuName}"/>
                                                    </a>
                                                </c:when>
                                                <c:when test="${childMenu.menuType eq 'URL'}">
                                                    <a class="menu-link" href="<c:out value='${childMenu.externalUrl}'/>"
                                                       <c:if test="${childMenu.openNewWindow}">target="_blank" rel="noopener noreferrer"</c:if>>
                                                        <c:out value="${childMenu.menuName}"/>
                                                    </a>
                                                </c:when>
                                                <c:otherwise><span class="menu-group-label"><c:out value="${childMenu.menuName}"/></span></c:otherwise>
                                            </c:choose>
                                        </li>
                                    </c:if>
                                </c:forEach>
                            </ul>
                        </li>
                    </c:if>
                </c:forEach>
            </ul>
            <c:if test="${not hasPcMenu}"><p class="empty-state">PC에 표시할 메뉴가 없습니다.</p></c:if>
        </section>

        <section class="preview-card mobile-preview" aria-labelledby="mobile-menu-title">
            <h2 id="mobile-menu-title">모바일 메뉴</h2>
            <c:set var="hasMobileMenu" value="false"/>
            <ul class="menu-root-list">
                <c:forEach items="${previewMenus}" var="menuItem">
                    <c:if test="${empty menuItem.parentMenuId and menuItem.visible and menuItem.displayMobile}">
                        <c:set var="hasMobileMenu" value="true"/>
                        <li class="menu-root-item">
                            <c:choose>
                                <c:when test="${menuItem.menuType eq 'PAGE'}">
                                    <a class="menu-link" href="${pageContext.request.contextPath}/site/${currentSite.siteId}/page/${menuItem.pageId}">
                                        <c:out value="${menuItem.menuName}"/>
                                    </a>
                                </c:when>
                                <c:when test="${menuItem.menuType eq 'URL'}">
                                    <a class="menu-link" href="<c:out value='${menuItem.externalUrl}'/>"
                                       <c:if test="${menuItem.openNewWindow}">target="_blank" rel="noopener noreferrer"</c:if>>
                                        <c:out value="${menuItem.menuName}"/>
                                    </a>
                                </c:when>
                                <c:otherwise><span class="menu-group-label"><c:out value="${menuItem.menuName}"/></span></c:otherwise>
                            </c:choose>
                            <ul class="menu-child-list">
                                <c:forEach items="${previewMenus}" var="childMenu">
                                    <c:if test="${childMenu.parentMenuId eq menuItem.menuId and childMenu.visible and childMenu.displayMobile}">
                                        <li>
                                            <c:choose>
                                                <c:when test="${childMenu.menuType eq 'PAGE'}">
                                                    <a class="menu-link" href="${pageContext.request.contextPath}/site/${currentSite.siteId}/page/${childMenu.pageId}">
                                                        <c:out value="${childMenu.menuName}"/>
                                                    </a>
                                                </c:when>
                                                <c:when test="${childMenu.menuType eq 'URL'}">
                                                    <a class="menu-link" href="<c:out value='${childMenu.externalUrl}'/>"
                                                       <c:if test="${childMenu.openNewWindow}">target="_blank" rel="noopener noreferrer"</c:if>>
                                                        <c:out value="${childMenu.menuName}"/>
                                                    </a>
                                                </c:when>
                                                <c:otherwise><span class="menu-group-label"><c:out value="${childMenu.menuName}"/></span></c:otherwise>
                                            </c:choose>
                                        </li>
                                    </c:if>
                                </c:forEach>
                            </ul>
                        </li>
                    </c:if>
                </c:forEach>
            </ul>
            <c:if test="${not hasMobileMenu}"><p class="empty-state">모바일에 표시할 메뉴가 없습니다.</p></c:if>
        </section>
    </div>
</main>
</body>
</html>
