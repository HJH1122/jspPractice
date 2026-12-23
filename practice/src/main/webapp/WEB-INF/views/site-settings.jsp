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
        .branding-preview {
            display: grid;
            place-items: center;
            min-height: 116px;
            padding: 14px;
            border: 1px dashed #c3c4c7;
            border-radius: 10px;
            background: #fafafa;
            color: var(--muted);
        }
        .branding-preview img {
            max-width: 100%;
            max-height: 88px;
            object-fit: contain;
        }
        .branding-preview.favicon-preview img {
            width: 48px;
            height: 48px;
        }
        .branding-upload {
            display: flex;
            align-items: center;
            gap: 8px;
            flex-wrap: wrap;
        }
        .branding-upload input[type="file"] {
            max-width: 100%;
            font-size: 12px;
        }
        .branding-media-modal {
            position: fixed;
            inset: 0;
            z-index: 1000;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 20px;
            background: rgba(0,0,0,0.55);
        }
        .branding-media-modal.open { display: flex; }
        .branding-media-dialog {
            display: grid;
            grid-template-rows: auto minmax(0, 1fr);
            width: min(760px, 100%);
            max-height: min(80vh, 680px);
            overflow: hidden;
            border-radius: 12px;
            background: #fff;
            box-shadow: 0 12px 40px rgba(0,0,0,0.24);
        }
        .branding-media-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            padding: 16px 20px;
            border-bottom: 1px solid var(--border);
        }
        .branding-media-header h3 { margin: 0; font-size: 17px; }
        .branding-media-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            align-content: start;
            gap: 12px;
            overflow-y: auto;
            padding: 18px;
        }
        .branding-media-item {
            display: grid;
            gap: 8px;
            padding: 10px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--text);
            text-align: left;
            cursor: pointer;
        }
        .branding-media-item:hover,
        .branding-media-item:focus-visible {
            border-color: var(--accent);
            outline: 2px solid rgba(34,113,177,0.15);
        }
        .branding-media-item img {
            width: 100%;
            height: 110px;
            border-radius: 5px;
            background: #f0f0f1;
            object-fit: contain;
        }
        .branding-media-item span {
            overflow: hidden;
            font-size: 12px;
            text-overflow: ellipsis;
            white-space: nowrap;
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
            <h1 class="brand-title"><a href="${mainUrl}"><c:out value="${systemName}"/></a></h1>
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
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/statistics/visitors">방문자 통계</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/statistics/content">콘텐츠 통계</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings">
                    <li><a class="menu-leaf active" href="${siteSettingsUrl}" aria-current="page">사이트 설정</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/admin/settings">관리자 설정</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/admin/system-settings">시스템 설정</a></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">사이트 설정</h2>
                <p class="page-desc">사이트 일반 설정을 변경하고 저장합니다.</p>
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
                        <p class="section-desc">방문자 화면에 표시할 로고와 브라우저 탭 파비콘을 설정합니다.</p>
                    </div>
                    <form id="branding-settings-form" class="settings-form" method="post"
                          action="${pageContext.request.contextPath}/site/${currentSite.siteId}/settings/branding">
                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                        <div class="field">
                            <span class="field-label">사이트 로고</span>
                            <div class="branding-preview" id="logo-preview">
                                <c:choose>
                                    <c:when test="${not empty brandingForm.logoUrl}">
                                        <img src="<c:out value='${brandingForm.logoUrl}'/>" alt="사이트 로고 미리보기">
                                    </c:when>
                                    <c:otherwise>로고를 업로드해 주세요</c:otherwise>
                                </c:choose>
                            </div>
                            <input type="hidden" id="logo-url" name="logoUrl"
                                   value="<c:out value='${brandingForm.logoUrl}'/>">
                            <div class="branding-upload">
                                <input id="logo-file" type="file"
                                       accept="image/jpeg,image/png,image/gif,image/webp,image/svg+xml">
                                <button class="button" type="button" data-upload-target="logo">업로드</button>
                                <button class="button" type="button" data-open-media-picker="logo">미디어에서 선택</button>
                                <button class="button" type="button" data-clear-target="logo"
                                        <c:if test="${empty brandingForm.logoUrl}">hidden</c:if>>제거</button>
                            </div>
                            <span class="field-hint" id="logo-status" role="status">JPG, PNG, GIF, WebP, SVG 이미지, 최대 50MB</span>
                        </div>
                        <div class="field">
                            <span class="field-label">파비콘</span>
                            <div class="branding-preview favicon-preview" id="favicon-preview">
                                <c:choose>
                                    <c:when test="${not empty brandingForm.faviconUrl}">
                                        <img src="<c:out value='${brandingForm.faviconUrl}'/>" alt="파비콘 미리보기">
                                    </c:when>
                                    <c:otherwise>파비콘을 업로드해 주세요</c:otherwise>
                                </c:choose>
                            </div>
                            <input type="hidden" id="favicon-url" name="faviconUrl"
                                   value="<c:out value='${brandingForm.faviconUrl}'/>">
                            <div class="branding-upload">
                                <input id="favicon-file" type="file"
                                       accept="image/jpeg,image/png,image/gif,image/webp,image/svg+xml">
                                <button class="button" type="button" data-upload-target="favicon">업로드</button>
                                <button class="button" type="button" data-open-media-picker="favicon">미디어에서 선택</button>
                                <button class="button" type="button" data-clear-target="favicon"
                                        <c:if test="${empty brandingForm.faviconUrl}">hidden</c:if>>제거</button>
                            </div>
                            <span class="field-hint" id="favicon-status" role="status">정사각형 이미지를 권장합니다. JPG, PNG, GIF, WebP, SVG 지원</span>
                        </div>
                        <div class="form-actions">
                            <a class="button" href="${siteSettingsUrl}#branding">취소</a>
                            <button class="button primary" type="submit">브랜딩 저장</button>
                        </div>
                    </form>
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

<div class="branding-media-modal" id="branding-media-modal" role="dialog" aria-modal="true"
     aria-labelledby="branding-media-title">
    <div class="branding-media-dialog">
        <div class="branding-media-header">
            <h3 id="branding-media-title">공개 이미지 선택</h3>
            <button type="button" class="button" id="close-branding-media">닫기</button>
        </div>
        <div class="branding-media-list">
            <c:choose>
                <c:when test="${empty mediaItems}">
                    <p class="field-hint">선택할 공개 이미지가 없습니다. 이미지 파일을 업로드해 주세요.</p>
                </c:when>
                <c:otherwise>
                    <c:forEach items="${mediaItems}" var="item">
                        <button type="button" class="branding-media-item"
                                data-branding-media-url="<c:out value='${item.fileUrl}'/>">
                            <img src="<c:out value='${not empty item.thumbnailUrl ? item.thumbnailUrl : item.fileUrl}'/>"
                                 alt="">
                            <span><c:out value="${not empty item.title ? item.title : item.originalFilename}"/></span>
                        </button>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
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

    function updateBrandingPreview(target, imageUrl) {
        var preview = document.getElementById(target + "-preview");
        preview.textContent = "";
        if (!imageUrl) {
            preview.textContent = target === "logo" ? "로고를 업로드해 주세요" : "파비콘을 업로드해 주세요";
            return;
        }
        var image = document.createElement("img");
        image.src = imageUrl;
        image.alt = target === "logo" ? "사이트 로고 미리보기" : "파비콘 미리보기";
        preview.appendChild(image);
    }

    var brandingMediaModal = document.getElementById("branding-media-modal");
    var brandingMediaTarget = "";
    document.querySelectorAll("[data-open-media-picker]").forEach(function (button) {
        button.addEventListener("click", function () {
            brandingMediaTarget = button.getAttribute("data-open-media-picker");
            brandingMediaModal.classList.add("open");
        });
    });

    function closeBrandingMediaPicker() {
        brandingMediaModal.classList.remove("open");
        brandingMediaTarget = "";
    }

    document.getElementById("close-branding-media").addEventListener("click", closeBrandingMediaPicker);
    brandingMediaModal.addEventListener("click", function (event) {
        if (event.target === brandingMediaModal) closeBrandingMediaPicker();
    });
    document.querySelectorAll("[data-branding-media-url]").forEach(function (button) {
        button.addEventListener("click", function () {
            if (!brandingMediaTarget) return;
            var target = brandingMediaTarget;
            var imageUrl = button.getAttribute("data-branding-media-url");
            document.getElementById(target + "-url").value = imageUrl;
            updateBrandingPreview(target, imageUrl);
            document.querySelector("[data-clear-target='" + target + "']").hidden = false;
            document.getElementById(target + "-status").textContent = "선택한 뒤 브랜딩 저장을 눌러 반영하세요.";
            closeBrandingMediaPicker();
        });
    });

    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape" && brandingMediaModal.classList.contains("open")) {
            closeBrandingMediaPicker();
        }
    });

    document.querySelectorAll("[data-upload-target]").forEach(function (button) {
        button.addEventListener("click", function () {
            var target = button.getAttribute("data-upload-target");
            var fileInput = document.getElementById(target + "-file");
            var status = document.getElementById(target + "-status");
            var csrf = document.querySelector("#branding-settings-form input[name='${_csrf.parameterName}']");
            if (!fileInput.files || fileInput.files.length === 0) {
                status.textContent = "업로드할 이미지 파일을 선택해 주세요.";
                return;
            }

            var formData = new FormData();
            formData.append("file", fileInput.files[0]);
            formData.append("title", target === "logo" ? "사이트 로고" : "사이트 파비콘");
            if (csrf) formData.append(csrf.name, csrf.value);

            button.disabled = true;
            status.textContent = "이미지를 업로드하는 중입니다...";
            fetch("${pageContext.request.contextPath}/site/${currentSite.siteId}/settings/upload-image", {
                method: "POST",
                body: formData,
                headers: csrf ? { [csrf.name]: csrf.value } : {}
            }).then(function (response) {
                return response.json().then(function (body) {
                    if (!response.ok) throw new Error(body.message || "이미지를 업로드하지 못했습니다.");
                    return body;
                });
            }).then(function (body) {
                document.getElementById(target + "-url").value = body.imageUrl;
                updateBrandingPreview(target, body.imageUrl);
                document.querySelector("[data-clear-target='" + target + "']").hidden = false;
                status.textContent = body.message;
            }).catch(function (error) {
                status.textContent = error.message;
            }).finally(function () {
                button.disabled = false;
            });
        });
    });

    document.querySelectorAll("[data-clear-target]").forEach(function (button) {
        button.addEventListener("click", function () {
            var target = button.getAttribute("data-clear-target");
            document.getElementById(target + "-url").value = "";
            document.getElementById(target + "-file").value = "";
            updateBrandingPreview(target, "");
            button.hidden = true;
            document.getElementById(target + "-status").textContent = "제거한 뒤 브랜딩 저장을 눌러 반영하세요.";
        });
    });

</script>
</body>
</html>
