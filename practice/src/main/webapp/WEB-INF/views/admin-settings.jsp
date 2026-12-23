<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>관리자 설정</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
        .menu-group { margin: 2px 0; }
        .menu-group-toggle {
            display: flex;
            width: 100%;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            border: 0;
            border-left: 4px solid transparent;
            background: transparent;
            color: rgba(255,255,255,0.82);
            font: inherit;
            font-size: 14px;
            text-align: left;
            cursor: pointer;
        }
        .menu-group-toggle:hover,
        .menu-group-toggle:focus-visible {
            background: rgba(255,255,255,0.06);
            color: #fff;
            outline: none;
        }
        .menu-chevron {
            width: 8px;
            height: 8px;
            border-right: 1px solid currentColor;
            border-bottom: 1px solid currentColor;
            transform: rotate(45deg);
            transition: transform 0.15s ease;
        }
        .menu-group-toggle[aria-expanded="true"] .menu-chevron { transform: rotate(225deg); }
        .menu-submenu { margin: 0; padding: 0 0 6px; list-style: none; }
        .menu-submenu[hidden] { display: none; }
        .menu-leaf {
            display: block;
            padding: 9px 24px 9px 42px;
            border-left: 4px solid transparent;
            color: rgba(255,255,255,0.68);
            font-size: 13px;
        }
        .menu-leaf:hover,
        .menu-leaf.active {
            background: rgba(255,255,255,0.06);
            border-left-color: var(--accent);
            color: #fff;
        }
        .menu-leaf-unavailable { color: rgba(255,255,255,0.45); }
        .settings-grid { display: grid; gap: 18px; }
        .panel {
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 12px;
            background: var(--panel);
            box-shadow: 0 1px 2px var(--shadow);
        }
        .panel-header {
            padding: 18px 20px;
            border-bottom: 1px solid var(--border);
        }
        .section-title { margin: 0; font-size: 18px; }
        .section-desc {
            margin: 6px 0 0;
            color: var(--muted);
            font-size: 13px;
            line-height: 1.5;
        }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            padding: 20px;
        }
        .toggle-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            min-height: 58px;
            padding: 12px 0;
            border-bottom: 1px solid var(--border);
        }
        .toggle-row:last-child { border-bottom: 0; }
        .toggle-copy strong { display: block; font-size: 13px; }
        .toggle-copy span {
            display: block;
            margin-top: 4px;
            color: var(--muted);
            font-size: 12px;
        }
        .toggle {
            position: relative;
            width: 42px;
            height: 24px;
            flex: 0 0 auto;
        }
        .toggle input { position: absolute; opacity: 0; }
        .toggle-track {
            position: absolute;
            inset: 0;
            border-radius: 999px;
            background: #a7aaad;
            cursor: pointer;
            transition: background 0.15s ease;
        }
        .toggle-track::after {
            content: "";
            position: absolute;
            top: 3px;
            left: 3px;
            width: 18px;
            height: 18px;
            border-radius: 50%;
            background: #fff;
            box-shadow: 0 1px 2px rgba(0,0,0,0.2);
            transition: transform 0.15s ease;
        }
        .toggle input:checked + .toggle-track { background: var(--accent); }
        .toggle input:checked + .toggle-track::after { transform: translateX(18px); }
        .form-actions {
            grid-column: 1 / -1;
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            padding-top: 18px;
            border-top: 1px solid var(--border);
        }
        .notice {
            margin: 0 0 18px;
            padding: 12px 14px;
            border: 1px solid #c5d9ed;
            border-radius: 8px;
            background: #f0f6fc;
            color: #245780;
            font-size: 13px;
            line-height: 1.5;
        }
        .notice.success {
            border-color: #b8dfc5;
            background: #effaf2;
            color: #18743a;
        }
        @media (max-width: 700px) {
            .topbar { align-items: flex-start; flex-direction: column; }
            .toolbar { justify-content: flex-start; }
        }
        @media (max-width: 600px) {
            .form-grid { grid-template-columns: 1fr; }
            .field.full,
            .form-actions { grid-column: auto; }
            .form-actions { flex-direction: column-reverse; }
            .form-actions .button { width: 100%; }
        }
    </style>
</head>
<body>
<c:url value="/main" var="mainUrl"/>
<c:url value="/site/management" var="siteManagementUrl"/>
<c:url value="/site/settings" var="siteSettingsUrl"/>
<c:url value="/admin/settings" var="adminSettingsUrl"/>

<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${mainUrl}" style="color:inherit;text-decoration:none;"><c:out value="${systemName}"/></a></h1>
            <p class="brand-subtitle">WordPress 스타일 관리 화면</p>
        </div>
        <nav class="menu" aria-label="관리 메뉴">
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-content">
                    <span>콘텐츠</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-content" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/pages">페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/posts">게시글</a></li>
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
                    <li><a class="menu-leaf" href="${siteManagementUrl}">사이트 관리</a></li>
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
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings">
                    <li><a class="menu-leaf" href="${siteSettingsUrl}">사이트 설정</a></li>
                    <li><a class="menu-leaf active" href="${adminSettingsUrl}" aria-current="page">관리자 설정</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/admin/system-settings">시스템 설정</a></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">관리자 설정</h2>
                <p class="page-desc">관리자 운영 알림 항목을 설정합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <button class="button primary" type="submit" form="admin-settings-form">변경사항 저장</button>
            </div>
        </div>

        <c:if test="${not empty message}">
            <p class="notice success" role="status"><c:out value="${message}"/></p>
        </c:if>

        <form id="admin-settings-form" class="settings-grid" method="post"
              action="${pageContext.request.contextPath}/admin/settings/notifications">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
            <section class="panel" aria-labelledby="notification-title">
                <div class="panel-header">
                    <h3 class="section-title" id="notification-title">알림 설정</h3>
                    <p class="section-desc">대시보드 작업 알림에 표시할 항목을 선택합니다.</p>
                </div>
                <div class="form-grid">
                    <div class="field full">
                        <div class="toggle-row">
                            <div class="toggle-copy">
                                <strong>댓글 알림</strong>
                                <span>등록된 댓글 수를 대시보드 작업 알림에 표시합니다.</span>
                            </div>
                            <label class="toggle">
                                <input type="checkbox" name="commentNotifications"
                                       <c:if test="${notificationSettings.commentNotifications}">checked</c:if>>
                                <span class="toggle-track"></span>
                            </label>
                        </div>
                        <div class="toggle-row">
                            <div class="toggle-copy">
                                <strong>예약 발행 알림</strong>
                                <span>발행 예정 콘텐츠가 있으면 대시보드에 표시합니다.</span>
                            </div>
                            <label class="toggle">
                                <input type="checkbox" name="publishingNotifications"
                                       <c:if test="${notificationSettings.publishingNotifications}">checked</c:if>>
                                <span class="toggle-track"></span>
                            </label>
                        </div>
                        <div class="toggle-row">
                            <div class="toggle-copy">
                                <strong>미디어 알림</strong>
                                <span>미디어가 없으면 대시보드에 업로드 안내를 표시합니다.</span>
                            </div>
                            <label class="toggle">
                                <input type="checkbox" name="mediaNotifications"
                                       <c:if test="${notificationSettings.mediaNotifications}">checked</c:if>>
                                <span class="toggle-track"></span>
                            </label>
                        </div>
                    </div>
                    <div class="form-actions">
                        <button class="button" type="reset">입력 초기화</button>
                        <button class="button primary" type="submit">변경사항 저장</button>
                    </div>
                </div>
            </section>
        </form>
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
