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
        .row-actions .button { height: 34px; padding: 0 12px; font-size: 13px; }

        .popup-form {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
            padding: 24px;
        }

        .field { display: grid; gap: 8px; align-content: start; }
        .field.full { grid-column: 1 / -1; }
        .field label, .field-label { color: var(--text); font-size: 13px; font-weight: 700; }

        .field input[type="text"],
        .field input[type="url"],
        .field input[type="date"],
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
            <h1 class="brand-title"><a href="${mainUrl}" style="color: inherit; text-decoration: none;">Practice CMS</a></h1>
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
                    <li><span class="menu-leaf menu-leaf-unavailable">방문자 통계</span></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">콘텐츠 통계</span></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-settings">
                    <span>설정</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-settings" hidden>
                    <li><span class="menu-leaf menu-leaf-unavailable">사이트 설정</span></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">관리자 설정</span></li>
                    <li><span class="menu-leaf menu-leaf-unavailable">시스템 설정</span></li>
                </ul>
            </div>
        </nav>
    </aside>

    <main class="content">
        <div class="topbar">
            <div>
                <h2 class="page-title">팝업 관리</h2>
                <p class="page-desc">사이트 방문자에게 표시할 팝업의 종류와 노출 기간을 관리하는 화면 UI입니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드</a>
                <button class="button primary" type="button" disabled>팝업 등록</button>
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

        <p class="notice" role="note">팝업 목록은 선택한 사이트의 데이터입니다. 등록·수정·삭제와 필터 기능은 아직 연결되어 있지 않습니다.</p>

        <section class="summary" aria-label="팝업 현황">
            <article class="card">
                <p class="stat-label">전체 팝업</p>
                <p class="stat-value"><c:out value="${popupCount}"/></p>
                <p class="stat-note">등록된 팝업 수</p>
            </article>
            <article class="card">
                <p class="stat-label">노출 중</p>
                <p class="stat-value"><c:out value="${visiblePopupCount}"/></p>
                <p class="stat-note">현재 노출 설정된 팝업</p>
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
                <div class="toolbar">
                    <select aria-label="팝업 상태 필터">
                        <option>전체 상태</option>
                        <option>노출 중</option>
                        <option>예약</option>
                        <option>종료·숨김</option>
                    </select>
                    <select aria-label="팝업 유형 필터">
                        <option>전체 유형</option>
                        <option>레이어 팝업</option>
                        <option>모달 팝업</option>
                    </select>
                </div>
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
                                    <button class="button" type="button" disabled>수정</button>
                                    <button class="button" type="button" disabled>
                                        ${popup.visible ? '숨김' : '노출'}
                                    </button>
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
                    <h3 class="section-title" id="popup-form-title">팝업 등록</h3>
                    <p class="section-desc">팝업 콘텐츠와 노출 위치, 기간, 기기 옵션을 설정하는 폼 UI입니다.</p>
                </div>
            </div>
            <form class="popup-form" action="#" method="post" onsubmit="return false;">
                <div class="field">
                    <label for="popup-title">팝업명</label>
                    <input id="popup-title" type="text" placeholder="팝업명을 입력하세요">
                </div>
                <div class="field">
                    <label for="popup-type">팝업 유형</label>
                    <select id="popup-type">
                        <option>레이어 팝업</option>
                        <option>모달 팝업</option>
                    </select>
                </div>
                <div class="field full">
                    <label for="popup-image">이미지 URL</label>
                    <input id="popup-image" type="url" placeholder="https://example.com/popup.jpg">
                    <span class="field-hint">팝업 이미지가 표시될 영역의 예시입니다. 파일 선택 기능은 연결되지 않았습니다.</span>
                </div>
                <div class="field full">
                    <label for="popup-content">팝업 내용</label>
                    <textarea id="popup-content" placeholder="방문자에게 표시할 내용을 입력하세요"></textarea>
                </div>
                <div class="field">
                    <label>노출 위치</label>
                    <select aria-label="노출 위치">
                        <option>전체 페이지</option>
                        <option>메인 페이지</option>
                        <option>특정 페이지</option>
                    </select>
                </div>
                <div class="field">
                    <label>팝업 크기</label>
                    <div class="inline-fields">
                        <input type="number" min="200" value="480" aria-label="팝업 너비">
                        <input type="number" min="200" value="600" aria-label="팝업 높이">
                    </div>
                </div>
                <div class="field">
                    <label>노출 시작</label>
                    <div class="inline-fields">
                        <input type="date" aria-label="노출 시작일">
                        <input type="time" aria-label="노출 시작 시간">
                    </div>
                </div>
                <div class="field">
                    <label>노출 종료</label>
                    <div class="inline-fields">
                        <input type="date" aria-label="노출 종료일">
                        <input type="time" aria-label="노출 종료 시간">
                    </div>
                </div>
                <div class="field">
                    <span class="field-label">노출 기기</span>
                    <div class="check-options">
                        <label class="checkbox-option"><input type="checkbox" checked> PC</label>
                        <label class="checkbox-option"><input type="checkbox" checked> 모바일</label>
                    </div>
                </div>
                <div class="field">
                    <span class="field-label">노출 상태</span>
                    <label class="checkbox-option"><input type="checkbox" checked> 사이트에 노출</label>
                </div>
                <div class="field full">
                    <span class="field-label">다시 보지 않기</span>
                    <div class="check-options">
                        <label class="checkbox-option"><input type="checkbox"> 오늘 하루 보지 않기 표시</label>
                        <label class="checkbox-option"><input type="checkbox"> 닫기 버튼 표시</label>
                    </div>
                </div>
                <div class="form-actions">
                    <button class="button" type="reset">초기화</button>
                    <button class="button primary" type="button">저장</button>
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
</script>
</body>
</html>
