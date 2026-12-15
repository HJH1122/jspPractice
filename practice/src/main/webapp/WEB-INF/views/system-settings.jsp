<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>시스템 설정</title>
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
        .settings-grid { display: grid; gap: 18px; }
        .panel {
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 12px;
            background: var(--panel);
            box-shadow: 0 1px 2px var(--shadow);
        }
        .panel-header { padding: 18px 20px; border-bottom: 1px solid var(--border); }
        .section-title { margin: 0; font-size: 18px; }
        .section-desc { margin: 6px 0 0; color: var(--muted); font-size: 13px; line-height: 1.5; }
        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            padding: 20px;
        }
        .field { display: grid; gap: 7px; }
        .field label, .field-title { font-size: 13px; font-weight: 600; }
        .field input[type="text"], .field select {
            width: 100%;
            min-height: 40px;
            padding: 8px 10px;
            border: 1px solid var(--border);
            border-radius: 7px;
            background: var(--panel);
            color: inherit;
            font: inherit;
        }
        .field-hint { color: var(--muted); font-size: 12px; line-height: 1.5; }
        .field.full { grid-column: 1 / -1; }
        .check-options { display: flex; flex-wrap: wrap; gap: 10px 18px; }
        .check-option { display: inline-flex; align-items: center; gap: 7px; font-size: 13px; }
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
        .notice.error {
            border-color: #e6b8b8;
            background: #fff3f3;
            color: #9b2525;
        }
        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 8px;
            padding: 16px 20px;
            border-top: 1px solid var(--border);
        }
        .button[disabled] { cursor: not-allowed; opacity: 0.6; }
        @media (max-width: 700px) {
            .topbar { align-items: flex-start; flex-direction: column; }
            .toolbar { justify-content: flex-start; }
        }
        @media (max-width: 600px) {
            .form-grid { grid-template-columns: 1fr; }
            .field.full { grid-column: auto; }
        }
    </style>
</head>
<body>
<c:url value="/main" var="mainUrl"/>
<c:url value="/site/management" var="siteManagementUrl"/>
<c:url value="/site/settings" var="siteSettingsUrl"/>
<c:url value="/admin/settings" var="adminSettingsUrl"/>
<c:url value="/admin/system-settings" var="systemSettingsUrl"/>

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
                    <li><span class="menu-leaf">방문자 통계</span></li>
                    <li><span class="menu-leaf">콘텐츠 통계</span></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings">
                    <li><a class="menu-leaf" href="${siteSettingsUrl}">사이트 설정</a></li>
                    <li><a class="menu-leaf" href="${adminSettingsUrl}">관리자 설정</a></li>
                    <li><a class="menu-leaf active" href="${systemSettingsUrl}" aria-current="page">시스템 설정</a></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">시스템 설정</h2>
                <p class="page-desc">CMS 기본 정보와 미디어 업로드 정책을 관리합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <button class="button primary" type="submit" form="system-general-settings-form">일반 설정 저장</button>
            </div>
        </div>

        <c:if test="${not empty message}">
            <p class="notice success" role="status"><c:out value="${message}"/></p>
        </c:if>
        <c:if test="${not empty error}">
            <p class="notice error" role="alert"><c:out value="${error}"/></p>
        </c:if>
        <p class="notice" role="status">일반 설정은 저장됩니다. 업로드 설정은 아직 화면 시안이며 저장·적용되지 않습니다.</p>

        <div class="settings-grid">
            <section class="panel" aria-labelledby="general-title">
                <div class="panel-header">
                    <h3 class="section-title" id="general-title">일반 설정</h3>
                    <p class="section-desc">관리자 시스템에서 사용할 기본 이름과 표시 환경을 설정합니다.</p>
                </div>
                <form id="system-general-settings-form" class="form-grid" method="post"
                      action="${pageContext.request.contextPath}/admin/system-settings/general">
                    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                    <div class="field">
                        <label for="system-name">시스템 이름</label>
                        <input id="system-name" name="systemName" type="text" maxlength="100" required
                               value="<c:out value='${systemSettings.systemName}'/>">
                        <span class="field-hint">관리 화면에 표시할 이름입니다. 최대 100자까지 입력할 수 있습니다.</span>
                    </div>
                    <div class="field">
                        <label for="default-language">기본 언어</label>
                        <select id="default-language" name="defaultLanguage" required>
                            <option value="ko-KR" <c:if test="${systemSettings.defaultLanguage == 'ko-KR'}">selected</c:if>>한국어</option>
                            <option value="en-US" <c:if test="${systemSettings.defaultLanguage == 'en-US'}">selected</c:if>>English</option>
                        </select>
                        <span class="field-hint">새로 등록하는 사이트의 기본 언어로 사용됩니다. 기존 사이트와 관리 화면 번역에는 적용되지 않습니다.</span>
                    </div>
                    <div class="field">
                        <label for="default-timezone">기본 시간대</label>
                        <select id="default-timezone" name="defaultTimezone" required>
                            <option value="Asia/Seoul" <c:if test="${systemSettings.defaultTimezone == 'Asia/Seoul'}">selected</c:if>>서울 (Asia/Seoul)</option>
                            <option value="UTC" <c:if test="${systemSettings.defaultTimezone == 'UTC'}">selected</c:if>>협정 세계시 (UTC)</option>
                        </select>
                        <span class="field-hint">새로 등록하는 사이트의 기본 시간대로 사용됩니다. 기존 사이트의 시간대는 변경되지 않습니다.</span>
                    </div>
                    <div class="form-actions">
                        <button class="button" type="reset">초기화</button>
                        <button class="button primary" type="submit">일반 설정 저장</button>
                    </div>
                </form>
            </section>

            <section class="panel" aria-labelledby="upload-title">
                <div class="panel-header">
                    <h3 class="section-title" id="upload-title">업로드 설정</h3>
                    <p class="section-desc">미디어 라이브러리에서 사용할 파일 크기와 형식을 지정합니다.</p>
                </div>
                <div class="form-grid">
                    <div class="field">
                        <label for="max-upload-size">최대 업로드 크기</label>
                        <select id="max-upload-size">
                            <option value="10" selected>10 MB</option>
                            <option value="20">20 MB</option>
                            <option value="50">50 MB</option>
                        </select>
                        <span class="field-hint">파일 한 개당 허용할 최대 크기입니다.</span>
                    </div>
                    <div class="field full">
                        <span class="field-title">허용 파일 형식</span>
                        <div class="check-options">
                            <label class="check-option"><input type="checkbox" checked> JPG/JPEG</label>
                            <label class="check-option"><input type="checkbox" checked> PNG</label>
                            <label class="check-option"><input type="checkbox" checked> GIF</label>
                            <label class="check-option"><input type="checkbox" checked> WEBP</label>
                            <label class="check-option"><input type="checkbox" checked> PDF</label>
                        </div>
                        <span class="field-hint">선택한 형식만 업로드할 수 있도록 하는 설정 항목입니다. 현재는 화면 표시용입니다.</span>
                    </div>
                </div>
            </section>
        </div>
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
