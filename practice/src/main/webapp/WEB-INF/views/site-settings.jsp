<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>사이트 설정</title>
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

        .settings-layout {
            display: grid;
            grid-template-columns: 220px minmax(0, 1fr);
            align-items: start;
            gap: 18px;
        }
        .settings-nav {
            position: sticky;
            top: 24px;
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 10px;
            background: var(--panel);
        }
        .settings-nav a {
            display: block;
            padding: 13px 16px;
            border-left: 3px solid transparent;
            color: var(--muted);
            font-size: 13px;
            font-weight: 600;
        }
        .settings-nav a:hover,
        .settings-nav a.active {
            border-left-color: var(--accent);
            background: #f7fafc;
            color: var(--accent);
        }
        .settings-content {
            display: grid;
            gap: 18px;
        }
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
        .settings-form {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            padding: 20px;
        }
        .field {
            display: grid;
            align-content: start;
            gap: 8px;
        }
        .field.full { grid-column: 1 / -1; }
        .field label,
        .field-label {
            font-size: 13px;
            font-weight: 700;
        }
        .field input,
        .field select,
        .field textarea {
            width: 100%;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--text);
            font: inherit;
            font-size: 14px;
        }
        .field input,
        .field select { height: 42px; padding: 0 12px; }
        .field textarea { min-height: 92px; padding: 10px 12px; resize: vertical; }
        .field input:focus,
        .field select:focus,
        .field textarea:focus {
            outline: 2px solid rgba(34,113,177,0.16);
            border-color: var(--accent);
        }
        .field-hint {
            color: var(--muted);
            font-size: 12px;
            line-height: 1.5;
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
        .toggle-copy strong {
            display: block;
            font-size: 13px;
        }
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
        .toggle input {
            position: absolute;
            opacity: 0;
        }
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
        .logo-preview {
            display: grid;
            place-items: center;
            height: 116px;
            border: 1px dashed #c3c4c7;
            border-radius: 10px;
            background: #fafafa;
            color: var(--muted);
            font-size: 13px;
        }
        .form-actions {
            grid-column: 1 / -1;
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            padding-top: 18px;
            border-top: 1px solid var(--border);
        }
        .ui-notice {
            margin: 0 0 18px;
            padding: 12px 14px;
            border-radius: 8px;
            font-size: 13px;
        }
        .ui-notice.success {
            border: 1px solid #b8dfc5;
            background: #effaf2;
            color: #18743a;
        }
        .ui-notice.error {
            border: 1px solid #f0b7b9;
            background: #fcf0f1;
            color: #b32d2e;
        }
        .site-select {
            display: inline-grid;
            gap: 7px;
            margin-bottom: 18px;
            color: var(--muted);
            font-size: 12px;
            font-weight: 700;
        }
        .site-select select {
            min-width: 240px;
            height: 40px;
            padding: 0 12px;
            border: 1px solid var(--border);
            border-radius: 6px;
            background: #fff;
        }
        @media (max-width: 900px) {
            .settings-layout { grid-template-columns: 1fr; }
            .settings-nav {
                position: static;
                display: flex;
                overflow-x: auto;
            }
            .settings-nav a { white-space: nowrap; }
        }
        @media (max-width: 600px) {
            .settings-form { grid-template-columns: 1fr; }
            .field.full,
            .form-actions { grid-column: auto; }
            .form-actions,
            .toolbar { flex-direction: column-reverse; align-items: stretch; }
            .form-actions .button,
            .toolbar .button { width: 100%; }
        }
    </style>
</head>
<body>
<c:url value="/main" var="mainUrl"/>
<c:url value="/site/management" var="siteManagementUrl"/>
<c:url value="/site/${currentSite.siteId}/main-page" var="siteMainPageUrl"/>
<c:url value="/site/${currentSite.siteId}/menu" var="siteMenuUrl"/>
<c:url value="/site/${currentSite.siteId}/banner" var="siteBannerUrl"/>
<c:url value="/site/${currentSite.siteId}/settings" var="siteSettingsUrl"/>

<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${mainUrl}">Practice CMS</a></h1>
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
                    <li><a class="menu-leaf" href="${siteMainPageUrl}">메인 페이지</a></li>
                    <li><a class="menu-leaf" href="${siteMenuUrl}">메뉴 관리</a></li>
                    <li><a class="menu-leaf" href="${siteBannerUrl}">배너 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/popup">팝업 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-statistics">
                    <span>통계</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-statistics" hidden>
                    <li><span class="menu-leaf menu-leaf-unavailable">방문자 통계</span></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">콘텐츠 통계</span></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings">
                    <li><a class="menu-leaf active" href="${siteSettingsUrl}" aria-current="page">사이트 설정</a></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">관리자 설정</span></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">시스템 설정</span></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">사이트 설정</h2>
                <p class="page-desc">사이트 일반 설정을 변경하고 저장합니다. 브랜딩과 공개 설정은 아직 적용되지 않습니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <button class="button primary" type="submit" form="site-settings-form">변경사항 저장</button>
            </div>
        </div>

        <label class="site-select">
            관리 사이트
            <select id="managed-site" aria-label="관리 사이트 선택">
                <c:forEach items="${sites}" var="site">
                    <option value="${pageContext.request.contextPath}/site/${site.siteId}/settings"
                            ${site.siteId eq currentSite.siteId ? 'selected' : ''}>
                        <c:out value="${site.siteName}"/>
                    </option>
                </c:forEach>
            </select>
        </label>

        <c:if test="${not empty message}">
            <p class="ui-notice success" role="status"><c:out value="${message}"/></p>
        </c:if>
        <c:if test="${not empty error}">
            <p class="ui-notice error" role="alert"><c:out value="${error}"/></p>
        </c:if>

        <div class="settings-layout">
            <nav class="settings-nav" aria-label="사이트 설정 항목">
                <a class="active" href="#general">일반</a>
                <a href="#branding">브랜딩</a>
                <a href="#public">공개 설정</a>
            </nav>

            <div class="settings-content">
                <form id="site-settings-form" method="post"
                      action="${pageContext.request.contextPath}/site/${currentSite.siteId}/settings/general">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <section class="panel" id="general">
                        <div class="panel-header">
                            <h3 class="section-title">일반 설정</h3>
                            <p class="section-desc">방문자에게 표시되는 사이트의 기본 정보입니다.</p>
                        </div>
                        <div class="settings-form">
                            <div class="field">
                                <label for="site-name">사이트 이름</label>
                                <input id="site-name" name="siteName" type="text" maxlength="100"
                                       value="<c:out value='${settingsForm.siteName}'/>" required>
                            </div>
                            <div class="field">
                                <label for="site-tagline">사이트 설명</label>
                                <input id="site-tagline" name="tagline" type="text" maxlength="160"
                                       placeholder="한 줄 소개를 입력하세요"
                                       value="<c:out value='${settingsForm.tagline}'/>">
                            </div>
                            <div class="field full">
                                <label for="site-url">사이트 주소</label>
                                <input id="site-url" name="siteUrl" type="url" maxlength="500"
                                       placeholder="https://example.com"
                                       value="<c:out value='${settingsForm.siteUrl}'/>">
                                <span class="field-hint">사이트의 대표 공개 주소입니다.</span>
                            </div>
                            <div class="field">
                                <label for="language">언어</label>
                                <select id="language" name="language">
                                    <option value="ko-KR" ${settingsForm.language eq 'ko-KR' ? 'selected' : ''}>한국어 (ko-KR)</option>
                                    <option value="en-US" ${settingsForm.language eq 'en-US' ? 'selected' : ''}>English (en-US)</option>
                                    <option value="ja-JP" ${settingsForm.language eq 'ja-JP' ? 'selected' : ''}>日本語 (ja-JP)</option>
                                </select>
                            </div>
                            <div class="field">
                                <label for="timezone">시간대</label>
                                <select id="timezone" name="timezone">
                                    <option value="Asia/Seoul" ${settingsForm.timezone eq 'Asia/Seoul' ? 'selected' : ''}>대한민국 표준시 (UTC+09:00)</option>
                                    <option value="UTC" ${settingsForm.timezone eq 'UTC' ? 'selected' : ''}>협정 세계시 (UTC)</option>
                                </select>
                            </div>
                            <div class="form-actions">
                                <a class="button" href="${siteSettingsUrl}">취소</a>
                                <button class="button primary" type="submit">변경사항 저장</button>
                            </div>
                        </div>
                    </section>
                </form>

                    <section class="panel" id="branding">
                        <div class="panel-header">
                            <h3 class="section-title">브랜딩</h3>
                            <p class="section-desc">사이트 로고와 파비콘을 설정합니다.</p>
                        </div>
                        <div class="settings-form">
                            <div class="field">
                                <span class="field-label">사이트 로고</span>
                                <div class="logo-preview">로고 이미지를 선택해 주세요</div>
                                <button class="button" type="button">미디어에서 선택</button>
                            </div>
                            <div class="field">
                                <span class="field-label">파비콘</span>
                                <div class="logo-preview" style="height:116px;">파비콘 미리보기</div>
                                <button class="button" type="button">이미지 업로드</button>
                            </div>
                        </div>
                    </section>

                    <section class="panel" id="public">
                        <div class="panel-header">
                            <h3 class="section-title">공개 설정</h3>
                            <p class="section-desc">방문자 화면의 공개 상태와 접근 옵션을 설정합니다.</p>
                        </div>
                        <div class="settings-form">
                            <div class="field full">
                                <div class="toggle-row">
                                    <div class="toggle-copy">
                                        <strong>사이트 공개</strong>
                                        <span>방문자가 사이트를 볼 수 있습니다.</span>
                                    </div>
                                    <label class="toggle">
                                        <input type="checkbox" name="publicSite" checked>
                                        <span class="toggle-track"></span>
                                    </label>
                                </div>
                                <div class="toggle-row">
                                    <div class="toggle-copy">
                                        <strong>관리자 로그인 필요</strong>
                                        <span>관리자 기능에는 로그인 인증을 요구합니다.</span>
                                    </div>
                                    <label class="toggle">
                                        <input type="checkbox" name="requireLogin" checked>
                                        <span class="toggle-track"></span>
                                    </label>
                                </div>
                                <div class="toggle-row">
                                    <div class="toggle-copy">
                                        <strong>점검 모드</strong>
                                        <span>점검 중에는 방문자 화면을 비활성화합니다.</span>
                                    </div>
                                    <label class="toggle">
                                        <input type="checkbox" name="maintenanceMode">
                                        <span class="toggle-track"></span>
                                    </label>
                                </div>
                            </div>
                        </div>
                    </section>
            </div>
        </div>
    </main>
</div>

<script>
    document.getElementById("managed-site").addEventListener("change", function () {
        if (this.value) window.location.href = this.value;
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
