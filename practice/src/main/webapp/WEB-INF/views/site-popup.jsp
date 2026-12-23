<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<c:url value="/main" var="mainUrl"/>
<c:url value="/site/management" var="siteManagementUrl"/>
<c:url value="/site/${currentSite.siteId}/main-page" var="siteMainPageUrl"/>
<c:url value="/site/${currentSite.siteId}/menu" var="siteMenuUrl"/>
<c:url value="/site/${currentSite.siteId}/banner" var="siteBannerUrl"/>
<c:url value="/site/${currentSite.siteId}/popup" var="sitePopupUrl"/>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>팝업 관리</title>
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
        .menu-group-toggle:focus-visible { color: #fff; outline: none; }

        .menu-chevron {
            width: 7px;
            height: 7px;
            border-right: 1px solid currentColor;
            border-bottom: 1px solid currentColor;
            transform: rotate(45deg);
            transition: transform 0.15s ease;
        }

        .menu-group-toggle[aria-expanded="true"] .menu-chevron { transform: rotate(225deg); }
        .menu-submenu { margin: 0; padding: 0; list-style: none; }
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
            border-radius: 12px;
            background: var(--panel);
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

        .section-title { margin: 0; font-size: 18px; font-weight: 700; }
        .section-desc { margin: 6px 0 0; color: var(--muted); font-size: 13px; line-height: 1.6; }
        .table-wrap { overflow-x: auto; }

        .table th,
        .table td {
            padding: 14px 12px;
            border-bottom: 1px solid var(--border);
            text-align: left;
            vertical-align: middle;
        }

        .popup-title { font-weight: 700; }
        .popup-meta { margin-top: 4px; color: var(--muted); font-size: 12px; }

        .popup-thumb {
            width: 110px;
            height: 68px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: linear-gradient(135deg, #e8f1fb, #f7fbff);
            color: var(--muted);
            font-size: 12px;
            object-fit: cover;
        }

        .empty-state { padding: 28px 16px; color: var(--muted); text-align: center; }

        .row-actions { display: flex; flex-wrap: wrap; gap: 8px; }
        .row-actions form { margin: 0; }
        .row-actions .button { height: 34px; padding: 0 12px; font-size: 13px; }

        .popup-form {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            padding: 24px;
        }

        .field { display: grid; gap: 8px; align-content: start; }
        #popup-page-field[hidden] { display: none; }
        .field.full { grid-column: 1 / -1; }
        .field label, .field-label { color: var(--text); font-size: 13px; font-weight: 700; }

        .field input[type="text"],
        .field input[type="url"],
        .field input[type="date"],
        .field input[type="datetime-local"],
        .field input[type="time"],
        .field input[type="number"],
        .field select,
        .field textarea {
            width: 100%;
            min-height: 42px;
            padding: 10px 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--text);
            font: inherit;
        }

        .field textarea { min-height: 110px; resize: vertical; }
        .field-hint { color: var(--muted); font-size: 12px; line-height: 1.5; }
        .inline-fields { display: flex; flex-wrap: wrap; gap: 10px; }
        .inline-fields > * { flex: 1 1 150px; }

        .popup-upload-row { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
        .popup-upload-row input[type="file"] { min-width: 240px; max-width: 100%; }
        .popup-upload-status { min-height: 20px; color: var(--muted); font-size: 12px; }
        .popup-image-preview {
            width: 100%;
            min-height: 160px;
            max-height: 260px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #f7f8f9;
            color: var(--muted);
        }
        .popup-image-preview img { max-width: 100%; max-height: 260px; object-fit: contain; }

        .check-options { display: flex; flex-wrap: wrap; gap: 14px; }
        .checkbox-option { display: inline-flex; align-items: center; gap: 7px; font-size: 14px; }

        .form-actions {
            grid-column: 1 / -1;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }

        .notice {
            margin: 0 0 18px;
            padding: 14px 16px;
            border: 1px solid #d7e3f4;
            border-radius: 10px;
            background: #f4f8fd;
            color: #35516b;
            font-size: 13px;
            line-height: 1.6;
        }
        .error-notice { border-color: #f0c4c4; background: #fff5f5; color: #8a2424; }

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

        .empty-hint { padding: 28px 12px; color: var(--muted); text-align: center; }

        @media (max-width: 960px) {
            .topbar, .panel-header { flex-direction: column; align-items: stretch; }
            .toolbar { justify-content: flex-start; }
            .popup-form { grid-template-columns: 1fr; }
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
                    <li><a class="menu-leaf" href="${siteBannerUrl}">배너 관리</a></li>
                    <li><a class="menu-leaf active" href="${sitePopupUrl}" aria-current="page">팝업 관리</a></li>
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
                <h2 class="page-title">팝업 관리</h2>
                <p class="page-desc">사이트 방문자에게 표시할 팝업을 등록하고 유형과 노출 기간을 관리합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <a class="button primary" href="${sitePopupUrl}/new#popup-form">팝업 등록</a>
            </div>
        </div>

        <label class="site-select">
            관리 사이트
            <select id="managed-site" aria-label="관리 사이트 선택">
                <c:forEach items="${sites}" var="site">
                    <option value="${pageContext.request.contextPath}/site/${site.siteId}/popup"
                            ${site.siteId eq currentSite.siteId ? 'selected' : ''}>
                        <c:out value="${site.siteName}"/>
                    </option>
                </c:forEach>
            </select>
        </label>

        <c:if test="${not empty message}">
            <p class="notice" role="status"><c:out value="${message}"/></p>
        </c:if>
        <c:if test="${not empty error}">
            <p class="notice error-notice" role="alert"><c:out value="${error}"/></p>
        </c:if>

        <section class="summary" aria-label="팝업 현황">
            <article class="card">
                <p class="stat-label">전체 팝업</p>
                <p class="stat-value"><c:out value="${popupCount}"/></p>
                <p class="stat-note">등록된 팝업 수</p>
            </article>
            <article class="card">
                <p class="stat-label">노출 중</p>
                <p class="stat-value"><c:out value="${visiblePopupCount}"/></p>
                <p class="stat-note">현재 노출 기간에 해당하는 팝업</p>
            </article>
            <article class="card">
                <p class="stat-label">노출 예약</p>
                <p class="stat-value"><c:out value="${scheduledPopupCount}"/></p>
                <p class="stat-note">시작일 전 팝업</p>
            </article>
            <article class="card">
                <p class="stat-label">종료·숨김</p>
                <p class="stat-value"><c:out value="${endedOrHiddenPopupCount}"/></p>
                <p class="stat-note">기간 종료 또는 숨김 상태</p>
            </article>
        </section>

        <section class="panel" aria-labelledby="popup-list-title">
            <div class="panel-header">
                <div>
                    <h3 class="section-title" id="popup-list-title">팝업 목록</h3>
                    <p class="section-desc">팝업 유형, 노출 기간, 노출 기기와 상태를 확인합니다.</p>
                </div>
                <form class="toolbar" action="${sitePopupUrl}" method="get">
                    <select name="status" aria-label="팝업 상태 필터">
                        <option value="" ${empty selectedStatus ? 'selected' : ''}>전체 상태</option>
                        <option value="VISIBLE" ${selectedStatus eq 'VISIBLE' ? 'selected' : ''}>노출 중</option>
                        <option value="SCHEDULED" ${selectedStatus eq 'SCHEDULED' ? 'selected' : ''}>노출 예약</option>
                        <option value="ENDED_HIDDEN" ${selectedStatus eq 'ENDED_HIDDEN' ? 'selected' : ''}>종료·숨김</option>
                    </select>
                    <select name="popupType" aria-label="팝업 유형 필터">
                        <option value="" ${empty selectedPopupType ? 'selected' : ''}>전체 유형</option>
                        <option value="LAYER" ${selectedPopupType eq 'LAYER' ? 'selected' : ''}>레이어 팝업</option>
                        <option value="MODAL" ${selectedPopupType eq 'MODAL' ? 'selected' : ''}>모달 팝업</option>
                    </select>
                    <button class="button" type="submit">필터 적용</button>
                    <a class="button" href="${sitePopupUrl}">초기화</a>
                </form>
            </div>
            <div class="table-wrap">
                <table class="table">
                    <thead>
                    <tr>
                        <th scope="col">팝업</th>
                        <th scope="col">미리보기</th>
                        <th scope="col">유형</th>
                        <th scope="col">노출 기간</th>
                        <th scope="col">노출 기기</th>
                        <th scope="col">상태</th>
                        <th scope="col">관리</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${popups}" var="popup">
                        <tr>
                            <td>
                                <div class="popup-title"><c:out value="${popup.title}"/></div>
                                <div class="popup-meta"><c:out value="${popup.displayLocationLabel}"/></div>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${not empty popup.imageUrl}">
                                        <img class="popup-thumb" src="<c:out value='${popup.imageUrl}'/>"
                                             alt="<c:out value='${popup.title}'/> 미리보기">
                                    </c:when>
                                    <c:otherwise>
                                        <div class="popup-thumb">이미지 없음</div>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td><c:out value="${popup.popupTypeLabel}"/></td>
                            <td><c:out value="${popup.exposurePeriodDisplay}"/></td>
                            <td><c:out value="${popup.deviceDisplay}"/></td>
                            <td>
                                <span class="badge ${popup.exposureStatusCssClass}">
                                    <c:out value="${popup.exposureStatus}"/>
                                </span>
                            </td>
                            <td>
                                <div class="row-actions">
                                    <a class="button" href="${sitePopupUrl}/${popup.popupId}/edit#popup-form">수정</a>
                                    <form method="post" action="${sitePopupUrl}/${popup.popupId}/visibility">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <input type="hidden" name="visible" value="${not popup.visible}">
                                        <button class="button" type="submit">
                                            <c:out value="${popup.visible ? '숨김' : '노출'}"/>
                                        </button>
                                    </form>
                                    <form method="post" action="${sitePopupUrl}/${popup.popupId}/delete"
                                          onsubmit="return confirm('이 팝업을 삭제하시겠습니까?');">
                                        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                                        <button class="button" type="submit">삭제</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty popups}">
                        <tr>
                            <td colspan="7" class="empty-state">등록된 팝업이 없습니다.</td>
                        </tr>
                    </c:if>
                    </tbody>
                </table>
            </div>
        </section>

        <section class="panel" id="popup-form" aria-labelledby="popup-form-title">
            <div class="panel-header">
                <div>
                    <h3 class="section-title" id="popup-form-title">
                        <c:out value="${editingPopup ? '팝업 정보 수정' : '팝업 등록'}"/>
                    </h3>
                    <p class="section-desc">팝업 콘텐츠와 노출 위치, 기간, 기기 옵션을 설정합니다.</p>
                </div>
            </div>
            <form class="popup-form" action="${sitePopupUrl}/save" method="post">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}">
                <input type="hidden" name="popupId" value="<c:out value='${popupForm.popupId}'/>">
                <div class="field">
                    <label for="popup-title">팝업명</label>
                    <input id="popup-title" name="title" type="text" maxlength="200" required
                           value="<c:out value='${popupForm.title}'/>" placeholder="팝업명을 입력하세요">
                </div>
                <div class="field">
                    <label for="popup-type">팝업 유형</label>
                    <select id="popup-type" name="popupType" required>
                        <option value="LAYER" ${popupForm.popupType eq 'LAYER' ? 'selected' : ''}>레이어 팝업</option>
                        <option value="MODAL" ${popupForm.popupType eq 'MODAL' ? 'selected' : ''}>모달 팝업</option>
                    </select>
                </div>
                <div class="field full">
                    <label for="popup-image">이미지 URL</label>
                    <input id="popup-image" name="imageUrl" type="text" maxlength="2000"
                           value="<c:out value='${popupForm.imageUrl}'/>" placeholder="https://example.com/popup.jpg">
                    <span class="field-hint">이미지 주소를 입력하거나 이미지 파일을 업로드해 주세요.</span>
                    <div class="popup-upload-row">
                        <input id="popup-image-file" type="file"
                               accept="image/jpeg,image/png,image/gif,image/webp,image/svg+xml">
                        <button class="button" id="popup-upload-button" type="button">이미지 업로드</button>
                    </div>
                    <span id="popup-upload-status" class="popup-upload-status" role="status" aria-live="polite"></span>
                    <div class="popup-image-preview" id="popup-image-preview">
                        <c:choose>
                            <c:when test="${not empty popupForm.imageUrl}">
                                <img src="<c:out value='${popupForm.imageUrl}'/>" alt="팝업 이미지 미리보기">
                            </c:when>
                            <c:otherwise>
                                <span>팝업 이미지 미리보기</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
                <div class="field full">
                    <label for="popup-content">팝업 내용</label>
                    <textarea id="popup-content" name="content" maxlength="10000"
                              placeholder="방문자에게 표시할 내용을 입력하세요"><c:out value="${popupForm.content}"/></textarea>
                </div>
                <div class="field">
                    <label for="popup-location">노출 위치</label>
                    <select id="popup-location" name="displayLocation" required>
                        <option value="ALL" ${popupForm.displayLocation eq 'ALL' ? 'selected' : ''}>전체 페이지</option>
                        <option value="MAIN" ${popupForm.displayLocation eq 'MAIN' ? 'selected' : ''}>메인 페이지</option>
                        <option value="PAGE" ${popupForm.displayLocation eq 'PAGE' ? 'selected' : ''}>특정 페이지</option>
                    </select>
                </div>
                <div class="field" id="popup-page-field"
                     <c:if test="${popupForm.displayLocation ne 'PAGE'}">hidden</c:if>>
                    <label for="popup-page-id">노출 페이지</label>
                    <select id="popup-page-id" name="pageId" aria-describedby="popup-page-hint">
                        <c:choose>
                            <c:when test="${empty popupPageOptions}">
                                <option value="">등록된 사이트 페이지가 없습니다.</option>
                            </c:when>
                            <c:otherwise>
                                <option value="">페이지를 선택하세요</option>
                                <c:forEach items="${popupPageOptions}" var="page">
                                    <option value="${page.id}" ${popupForm.pageId eq page.id ? 'selected' : ''}>
                                        <c:out value="${page.title}"/> (<c:out value="${page.slug}"/>)
                                    </option>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </select>
                    <span class="field-hint" id="popup-page-hint">
                        특정 페이지를 선택했을 때만 저장됩니다.
                    </span>
                </div>
                <div class="field">
                    <label>팝업 크기</label>
                    <div class="inline-fields">
                        <input type="number" name="width" min="200" max="2000" required
                               value="<c:out value='${popupForm.width}'/>" aria-label="팝업 너비">
                        <input type="number" name="height" min="200" max="2000" required
                               value="<c:out value='${popupForm.height}'/>" aria-label="팝업 높이">
                    </div>
                </div>
                <div class="field">
                    <label>노출 시작</label>
                    <div class="inline-fields">
                        <input type="datetime-local" name="startAt" value="${popupForm.startAtInputValue}"
                               aria-label="노출 시작 일시">
                    </div>
                </div>
                <div class="field">
                    <label>노출 종료</label>
                    <div class="inline-fields">
                        <input type="datetime-local" name="endAt" value="${popupForm.endAtInputValue}"
                               aria-label="노출 종료 일시">
                    </div>
                </div>
                <div class="field">
                    <span class="field-label">노출 기기</span>
                    <div class="check-options">
                        <label class="checkbox-option"><input type="checkbox" name="displayPc" value="true"
                                                              <c:if test="${popupForm.displayPc}">checked</c:if>> PC</label>
                        <label class="checkbox-option"><input type="checkbox" name="displayMobile" value="true"
                                                              <c:if test="${popupForm.displayMobile}">checked</c:if>> 모바일</label>
                    </div>
                </div>
                <div class="field">
                    <span class="field-label">노출 상태</span>
                    <label class="checkbox-option"><input type="checkbox" name="visible" value="true"
                                                          <c:if test="${popupForm.visible}">checked</c:if>> 사이트에 노출</label>
                </div>
                <div class="field full">
                    <span class="field-label">다시 보지 않기</span>
                    <div class="check-options">
                        <label class="checkbox-option"><input type="checkbox" name="dismissToday" value="true"
                                                              <c:if test="${popupForm.dismissToday}">checked</c:if>> 오늘 하루 보지 않기 표시</label>
                        <label class="checkbox-option"><input type="checkbox" name="showCloseButton" value="true"
                                                              <c:if test="${popupForm.showCloseButton}">checked</c:if>> 닫기 버튼 표시</label>
                    </div>
                </div>
                <div class="form-actions">
                    <a class="button" href="${sitePopupUrl}">취소</a>
                    <button class="button primary" type="submit">
                        <c:out value="${editingPopup ? '변경사항 저장' : '팝업 등록'}"/>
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

    var popupLocation = document.getElementById("popup-location");
    var popupPageField = document.getElementById("popup-page-field");
    var popupPageId = document.getElementById("popup-page-id");

    function updatePopupPageRequirement() {
        var pageLocationSelected = popupLocation.value === "PAGE";
        popupPageField.hidden = !pageLocationSelected;
        popupPageId.required = pageLocationSelected;
        if (!pageLocationSelected) {
            popupPageId.value = "";
        }
    }

    popupLocation.addEventListener("change", updatePopupPageRequirement);
    updatePopupPageRequirement();

    var popupImageUrlInput = document.getElementById("popup-image");
    var popupImageFileInput = document.getElementById("popup-image-file");
    var popupUploadButton = document.getElementById("popup-upload-button");
    var popupUploadStatus = document.getElementById("popup-upload-status");
    var popupImagePreview = document.getElementById("popup-image-preview");

    function updatePopupImagePreview() {
        var url = popupImageUrlInput.value.trim();
        popupImagePreview.innerHTML = "";
        if (!url) {
            var empty = document.createElement("span");
            empty.textContent = "팝업 이미지 미리보기";
            popupImagePreview.appendChild(empty);
            return;
        }
        var image = document.createElement("img");
        image.src = url;
        image.alt = "팝업 이미지 미리보기";
        popupImagePreview.appendChild(image);
    }

    popupImageUrlInput.addEventListener("input", updatePopupImagePreview);

    popupUploadButton.addEventListener("click", function () {
        if (!popupImageFileInput.files || popupImageFileInput.files.length === 0) {
            popupUploadStatus.textContent = "업로드할 이미지 파일을 선택해 주세요.";
            return;
        }

        var csrfInput = document.querySelector(".popup-form input[name='${_csrf.parameterName}']");
        var formData = new FormData();
        formData.append("file", popupImageFileInput.files[0]);
        formData.append("title", document.getElementById("popup-title").value || "팝업 이미지");

        popupUploadButton.disabled = true;
        popupUploadStatus.textContent = "이미지를 업로드하는 중입니다...";

        var headers = {};
        if (csrfInput) {
            headers[csrfInput.name] = csrfInput.value;
            formData.append(csrfInput.name, csrfInput.value);
        }

        fetch("${sitePopupUrl}/upload-image", {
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
            popupImageUrlInput.value = body.imageUrl;
            updatePopupImagePreview();
            popupUploadStatus.textContent = body.message;
        }).catch(function (error) {
            popupUploadStatus.textContent = error.message;
        }).finally(function () {
            popupUploadButton.disabled = false;
        });
    });
</script>
</body>
</html>
