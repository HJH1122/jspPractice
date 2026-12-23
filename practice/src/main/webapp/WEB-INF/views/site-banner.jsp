<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/main" var="mainUrl"/>
<c:url value="/site/management" var="siteManagementUrl"/>
<c:url value="/site/${currentSite.siteId}/main-page" var="siteMainPageUrl"/>
<c:url value="/site/${currentSite.siteId}/menu" var="siteMenuUrl"/>
<c:url value="/site/${currentSite.siteId}/banner" var="siteBannerUrl"/>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>배너 관리</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
        .menu-group { margin: 2px 0; }

        .menu-group-toggle {
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            border: 0;
            background: transparent;
            color: rgba(255,255,255,0.72);
            font-size: 12px;
            font-weight: 700;
            text-align: left;
            cursor: pointer;
        }

        .menu-group-toggle:hover,
        .menu-group-toggle:focus-visible {
            color: #fff;
            outline: none;
        }

        .menu-chevron {
            width: 7px;
            height: 7px;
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
            padding: 0;
            list-style: none;
        }

        .menu-submenu[hidden] { display: none; }

        .menu-leaf {
            display: block;
            padding: 10px 24px 10px 36px;
            color: rgba(255,255,255,0.75);
            font-size: 13px;
            border-left: 4px solid transparent;
        }

        .menu-leaf:hover,
        .menu-leaf.active {
            color: #fff;
            background: rgba(255,255,255,0.07);
            border-left-color: var(--accent);
        }

        .menu-leaf-unavailable { color: rgba(255,255,255,0.45); }

        .panel {
            margin-top: 18px;
            border: 1px solid var(--border);
            background: var(--panel);
            border-radius: 12px;
            box-shadow: 0 1px 2px var(--shadow);
        }

        .panel-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            padding: 20px 24px;
            border-bottom: 1px solid var(--border);
        }

        .section-title {
            margin: 0;
            font-size: 18px;
            font-weight: 700;
        }

        .section-desc {
            margin: 6px 0 0;
            color: var(--muted);
            font-size: 13px;
            line-height: 1.6;
        }

        .table-wrap { overflow-x: auto; }

        .table th,
        .table td {
            padding: 14px 12px;
            border-bottom: 1px solid var(--border);
            text-align: left;
            vertical-align: middle;
        }

        .banner-name {
            font-weight: 700;
            color: var(--text);
        }

        .banner-meta {
            margin-top: 4px;
            color: var(--muted);
            font-size: 12px;
        }

        .thumb {
            width: 120px;
            height: 64px;
            border-radius: 8px;
            border: 1px solid var(--border);
            background: linear-gradient(135deg, #e8f1fb 0%, #f7fbff 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--muted);
            font-size: 12px;
            font-weight: 600;
            overflow: hidden;
        }

        .thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .row-actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .row-actions .button {
            height: 34px;
            padding: 0 12px;
            font-size: 13px;
        }

        .banner-form {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            padding: 24px;
        }

        .field {
            display: grid;
            gap: 8px;
            align-content: start;
        }

        .field.full { grid-column: 1 / -1; }

        .field label,
        .field-label {
            font-size: 13px;
            font-weight: 700;
            color: var(--text);
        }

        .field input[type="text"],
        .field input[type="url"],
        .field input[type="date"],
        .field input[type="number"],
        .field select,
        .field textarea {
            width: 100%;
            min-height: 42px;
            padding: 10px 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            font: inherit;
            color: var(--text);
            background: #fff;
        }

        .field textarea {
            min-height: 96px;
            resize: vertical;
        }

        .field-hint {
            font-size: 12px;
            color: var(--muted);
            line-height: 1.5;
        }

        .banner-upload-row {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .banner-upload-row input[type="file"] {
            min-width: 240px;
            max-width: 100%;
        }

        .banner-image-preview {
            width: 100%;
            min-height: 180px;
            max-height: 260px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #f7f8f9;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            color: var(--muted);
        }

        .banner-image-preview img {
            width: 100%;
            max-height: 260px;
            object-fit: cover;
        }

        .upload-status {
            min-height: 20px;
            color: var(--muted);
            font-size: 12px;
        }

        .checkbox-option {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            font-weight: 500;
        }

        .form-actions {
            grid-column: 1 / -1;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            padding-top: 4px;
        }

        .ui-notice {
            margin: 0 0 18px;
            padding: 14px 16px;
            border: 1px solid #d7e3f4;
            border-radius: 10px;
            background: #f4f8fd;
            color: #35516b;
            font-size: 13px;
            line-height: 1.6;
        }

        .site-select {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 14px;
            font-weight: 600;
            color: var(--muted);
            margin-bottom: 18px;
        }

        .site-select select {
            min-height: 40px;
            padding: 0 12px;
            border: 1px solid var(--border);
            border-radius: 6px;
            font: inherit;
            color: var(--text);
            background: #fff;
        }

        .empty-hint {
            color: var(--muted);
            text-align: center;
            padding: 28px 12px;
        }

        .error-notice {
            border-color: #f0c4c4;
            background: #fff5f5;
            color: #8a2424;
        }

        @media (max-width: 960px) {
            .topbar,
            .panel-header { flex-direction: column; align-items: stretch; }
            .toolbar { justify-content: flex-start; }
            .banner-form { grid-template-columns: 1fr; }
            .form-actions { flex-direction: column-reverse; }
            .form-actions .button { width: 100%; }
        }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${mainUrl}" style="color: inherit; text-decoration: none;"><c:out value="${systemName}"/></a></h1>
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
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-site">
                    <span>사이트</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-site">
                    <li><a class="menu-leaf" href="${siteManagementUrl}">사이트 관리</a></li>
                    <li><a class="menu-leaf" href="${siteMainPageUrl}">메인 페이지</a></li>
                    <li><a class="menu-leaf" href="${siteMenuUrl}">메뉴 관리</a></li>
                    <li><a class="menu-leaf active" href="${siteBannerUrl}" aria-current="page">배너 관리</a></li>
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
                <h2 class="page-title">배너 관리</h2>
                <p class="page-desc">사이트에 노출할 배너를 등록하고 노출 순서와 기간을 관리합니다. 설정한 기간에 따라 방문자 화면 노출이 자동으로 시작·종료됩니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <a class="button primary" href="${siteBannerUrl}/new#banner-form">배너 등록</a>
            </div>
        </div>

        <label class="site-select">
            관리 사이트
            <select id="managed-site" aria-label="관리 사이트 선택">
                <c:forEach items="${sites}" var="site">
                    <option value="${pageContext.request.contextPath}/site/${site.siteId}/banner"
                            ${site.siteId eq currentSite.siteId ? 'selected' : ''}>
                        <c:out value="${site.siteName}"/>
                    </option>
                </c:forEach>
            </select>
        </label>

        <c:if test="${not empty message}">
            <p class="ui-notice" role="status"><c:out value="${message}"/></p>
        </c:if>
        <c:if test="${not empty error}">
            <p class="ui-notice error-notice" role="alert"><c:out value="${error}"/></p>
        </c:if>

        <section class="summary" aria-label="배너 현황">
            <article class="card">
                <p class="stat-label">전체 배너</p>
                <p class="stat-value"><c:out value="${bannerCount}"/></p>
                <p class="stat-note">등록된 배너 수</p>
            </article>
            <article class="card">
                <p class="stat-label">노출 중</p>
                <p class="stat-value"><c:out value="${visibleBannerCount}"/></p>
                <p class="stat-note">현재 사이트에 노출</p>
            </article>
            <article class="card">
                <p class="stat-label">노출 예약</p>
                <p class="stat-value"><c:out value="${scheduledBannerCount}"/></p>
                <p class="stat-note">시작일이 되면 자동 노출</p>
            </article>
            <article class="card">
                <p class="stat-label">비노출·기간 종료</p>
                <p class="stat-value"><c:out value="${hiddenBannerCount}"/></p>
                <p class="stat-note">수동 숨김 또는 노출 기간 종료</p>
            </article>
        </section>

        <section class="panel" aria-labelledby="banner-list-title">
            <div class="panel-header">
                <div>
                    <h3 class="section-title" id="banner-list-title">배너 목록</h3>
                    <p class="section-desc">등록된 배너의 이미지, 연결 대상, 노출 기간과 상태를 확인합니다.</p>
                </div>
            </div>
            <div class="table-wrap">
                <table class="table">
                    <thead>
                    <tr>
                        <th scope="col">배너</th>
                        <th scope="col">이미지</th>
                        <th scope="col">연결 대상</th>
                        <th scope="col">노출 기간</th>
                        <th scope="col">노출 순서</th>
                        <th scope="col">상태</th>
                        <th scope="col">관리</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${banners}" var="banner">
                        <tr>
                            <td>
                                <div class="banner-name"><c:out value="${banner.bannerName}"/></div>
                                <div class="banner-meta"><c:out value="${banner.positionLabel}"/></div>
                            </td>
                            <td>
                                <div class="thumb">
                                    <img src="<c:out value='${banner.imageUrl}'/>" alt="<c:out value='${banner.bannerName}'/>">
                                </div>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${banner.linkType eq 'NONE'}">연결 없음</c:when>
                                    <c:otherwise><c:out value="${banner.linkTarget}"/></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty banner.startDate}"><c:out value="${banner.startDate}"/></c:when>
                                    <c:otherwise>시작일 미설정</c:otherwise>
                                </c:choose>
                                ~
                                <c:choose>
                                    <c:when test="${not empty banner.endDate}"><c:out value="${banner.endDate}"/></c:when>
                                    <c:otherwise>종료일 미설정</c:otherwise>
                                </c:choose>
                            </td>
                            <td><c:out value="${banner.displayOrder}"/></td>
                            <td>
                                <span class="badge ${banner.exposureStatusCssClass}">
                                    <c:out value="${banner.exposureStatus}"/>
                                </span>
                            </td>
                            <td>
                                <div class="row-actions">
                                    <a class="button" href="${siteBannerUrl}/${banner.bannerId}/edit">수정</a>
                                    <form method="post" action="${siteBannerUrl}/${banner.bannerId}/visibility">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <input type="hidden" name="visible" value="${not banner.visible}">
                                        <button class="button" type="submit">
                                            <c:out value="${banner.visible ? '숨김' : '노출'}"/>
                                        </button>
                                    </form>
                                    <form method="post" action="${siteBannerUrl}/${banner.bannerId}/delete"
                                          onsubmit="return confirm('이 배너를 삭제하시겠습니까?');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button class="button" type="submit">삭제</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty banners}">
                        <tr>
                            <td colspan="7" class="empty-hint">등록된 배너가 없습니다.</td>
                        </tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </section>

        <section class="panel" id="banner-form" aria-labelledby="banner-form-title">
            <div class="panel-header">
                <div>
                    <h3 class="section-title" id="banner-form-title">
                        <c:out value="${editingBanner ? '배너 정보 수정' : '배너 등록'}"/>
                    </h3>
                    <p class="section-desc">배너 기본 정보, 이미지, 연결 대상, 노출 기간을 입력합니다.</p>
                </div>
            </div>
            <form class="banner-form" action="${siteBannerUrl}/save" method="post">
                <input id="banner-csrf" type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <input type="hidden" name="bannerId" value="<c:out value='${bannerForm.bannerId}'/>">
                <div class="field">
                    <label for="banner-name">배너명</label>
                    <input id="banner-name" type="text" name="bannerName" maxlength="100" required
                           value="<c:out value='${bannerForm.bannerName}'/>" placeholder="배너명을 입력하세요">
                </div>
                <div class="field">
                    <label for="banner-position">노출 위치</label>
                    <select id="banner-position" name="position">
                        <option value="MAIN_TOP" ${bannerForm.position eq 'MAIN_TOP' ? 'selected' : ''}>메인 상단</option>
                        <option value="MAIN_MIDDLE" ${bannerForm.position eq 'MAIN_MIDDLE' ? 'selected' : ''}>메인 중단</option>
                        <option value="MAIN_BOTTOM" ${bannerForm.position eq 'MAIN_BOTTOM' ? 'selected' : ''}>메인 하단</option>
                    </select>
                </div>
                <div class="field full">
                    <label for="banner-image">이미지 URL</label>
                    <input id="banner-image" type="text" name="imageUrl" maxlength="2000" required
                           value="<c:out value='${bannerForm.imageUrl}'/>" placeholder="https://example.com/banner.jpg">
                    <span class="field-hint">http 또는 https 이미지 주소나 사이트 내부 이미지 경로를 입력하세요.</span>
                    <div class="banner-upload-row">
                        <input id="banner-image-file" type="file" accept="image/jpeg,image/png,image/gif,image/webp,image/svg+xml">
                        <button class="button" id="banner-upload-button" type="button">이미지 업로드</button>
                    </div>
                    <span id="banner-upload-status" class="upload-status" role="status"></span>
                    <div class="banner-image-preview" id="banner-image-preview">
                        <c:choose>
                            <c:when test="${not empty bannerForm.imageUrl}">
                                <img id="banner-preview-img" src="<c:out value='${bannerForm.imageUrl}'/>" alt="배너 이미지 미리보기">
                            </c:when>
                            <c:otherwise>
                                <span id="banner-preview-empty">선택한 배너 이미지 미리보기</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
                <div class="field">
                    <label for="banner-link-type">연결 유형</label>
                    <select id="banner-link-type" name="linkType">
                        <option value="NONE" ${bannerForm.linkType eq 'NONE' ? 'selected' : ''}>연결 없음</option>
                        <option value="INTERNAL" ${bannerForm.linkType eq 'INTERNAL' ? 'selected' : ''}>내부 페이지</option>
                        <option value="EXTERNAL" ${bannerForm.linkType eq 'EXTERNAL' ? 'selected' : ''}>외부 URL</option>
                    </select>
                </div>
                <div class="field">
                    <label for="banner-link-target">연결 대상</label>
                    <input id="banner-link-target" type="text" name="linkTarget" maxlength="2000"
                           value="<c:out value='${bannerForm.linkTarget}'/>"
                           placeholder="/pages/example 또는 https://example.com">
                </div>
                <div class="field">
                    <label for="banner-start-date">노출 시작일</label>
                    <input id="banner-start-date" type="date" name="startDate" value="${bannerForm.startDate}">
                </div>
                <div class="field">
                    <label for="banner-end-date">노출 종료일</label>
                    <input id="banner-end-date" type="date" name="endDate" value="${bannerForm.endDate}">
                </div>
                <div class="field">
                    <label for="banner-order">노출 순서</label>
                    <input id="banner-order" type="number" name="displayOrder" min="1" required
                           value="<c:out value='${bannerForm.displayOrder}'/>">
                </div>
                <div class="field">
                    <span class="field-label">노출 상태</span>
                    <label class="checkbox-option">
                        <input type="checkbox" name="visible" value="true"
                               <c:if test="${bannerForm.visible}">checked</c:if>>
                        사이트에 노출
                    </label>
                    <span class="field-hint">체크 해제하면 배너가 숨김 상태로 저장됩니다.</span>
                </div>
                <div class="field full">
                    <label for="banner-description">설명</label>
                    <textarea id="banner-description" name="description" maxlength="2000"
                              placeholder="배너 설명 또는 관리자 메모를 입력하세요"><c:out value="${bannerForm.description}"/></textarea>
                </div>
                <div class="form-actions">
                    <a class="button" href="${siteBannerUrl}">취소</a>
                    <button class="button primary" type="submit">
                        <c:out value="${editingBanner ? '변경사항 저장' : '배너 등록'}"/>
                    </button>
                </div>
            </form>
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

    document.getElementById("managed-site").addEventListener("change", function (event) {
        window.location.href = event.target.value;
    });

    var imageUrlInput = document.getElementById("banner-image");
    var imageFileInput = document.getElementById("banner-image-file");
    var uploadButton = document.getElementById("banner-upload-button");
    var uploadStatus = document.getElementById("banner-upload-status");
    var imagePreview = document.getElementById("banner-image-preview");

    function updateBannerPreview() {
        var url = imageUrlInput.value.trim();
        imagePreview.innerHTML = "";
        if (!url) {
            var empty = document.createElement("span");
            empty.textContent = "선택한 배너 이미지 미리보기";
            imagePreview.appendChild(empty);
            return;
        }
        var image = document.createElement("img");
        image.src = url;
        image.alt = "배너 이미지 미리보기";
        imagePreview.appendChild(image);
    }

    imageUrlInput.addEventListener("input", updateBannerPreview);

    uploadButton.addEventListener("click", function () {
        if (!imageFileInput.files || imageFileInput.files.length === 0) {
            uploadStatus.textContent = "업로드할 이미지 파일을 선택해 주세요.";
            return;
        }

        var csrfInput = document.getElementById("banner-csrf");
        var formData = new FormData();
        formData.append("file", imageFileInput.files[0]);
        formData.append("title", document.getElementById("banner-name").value || "배너 이미지");

        uploadButton.disabled = true;
        uploadStatus.textContent = "이미지를 업로드하는 중입니다...";

        var headers = {};
        if (csrfInput) {
            headers[csrfInput.name] = csrfInput.value;
            formData.append(csrfInput.name, csrfInput.value);
        }

        fetch("${siteBannerUrl}/upload-image", {
            method: "POST",
            body: formData,
            headers: headers
        }).then(function (response) {
            return response.json().catch(function () {
                return {message: "업로드 응답을 처리하지 못했습니다."};
            }).then(function (body) {
                if (!response.ok) {
                    throw new Error(body.message || "이미지를 업로드하지 못했습니다.");
                }
                return body;
            });
        }).then(function (body) {
            imageUrlInput.value = body.imageUrl;
            updateBannerPreview();
            uploadStatus.textContent = body.message;
        }).catch(function (error) {
            uploadStatus.textContent = error.message;
        }).finally(function () {
            uploadButton.disabled = false;
        });
    });

    var linkType = document.getElementById("banner-link-type");
    var linkTarget = document.getElementById("banner-link-target");
    function updateLinkTargetRequirement() {
        var noLink = linkType.value === "NONE";
        linkTarget.disabled = noLink;
        linkTarget.required = !noLink;
        if (noLink) {
            linkTarget.value = "";
        }
    }
    linkType.addEventListener("change", updateLinkTargetRequirement);
    updateLinkTargetRequirement();
</script>
</body>
</html>