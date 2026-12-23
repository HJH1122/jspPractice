<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>미디어 라이브러리</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>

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

        .filter-actions {
            display: flex;
            gap: 10px;
            margin-left: auto;
        }

        .upload-panel {
            display: grid;
            grid-template-columns: 1.2fr 1fr 1fr 1fr;
            gap: 12px;
            padding: 16px;
            margin-bottom: 16px;
            border: 1px solid var(--border);
            border-radius: 10px;
            background: #fafafa;
        }

        .upload-panel input,
        .upload-panel select {
            width: 100%;
            min-height: 40px;
            border: 1px solid var(--border);
            border-radius: 8px;
            padding: 9px 10px;
            background: #fff;
            color: var(--text);
            font-size: 13px;
        }

        .upload-panel .file-input { grid-column: span 2; }

        .notice {
            padding: 12px 14px;
            margin-bottom: 16px;
            border: 1px solid rgba(0, 163, 42, 0.2);
            border-radius: 8px;
            background: rgba(0, 163, 42, 0.08);
            color: var(--success);
            font-size: 13px;
        }

        .notice.error {
            border-color: rgba(214, 54, 56, 0.2);
            background: rgba(214, 54, 56, 0.08);
            color: var(--danger);
        }

        .filters input,
        .filters select,
        .field input,
        .field select,
        .field textarea {
            width: 100%;
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 11px 12px;
            font-size: 14px;
            background: #fff;
            color: var(--text);
        }

        .search-box {
            min-width: 240px;
            flex: 1;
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
            vertical-align: middle;
        }

        .table th {
            color: var(--muted);
            font-weight: 600;
            background: #fafafa;
        }

        .file-cell {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .thumb {
            width: 44px;
            height: 44px;
            border-radius: 10px;
            border: 1px solid var(--border);
            background: linear-gradient(135deg, #eef5ff 0%, #f8f9fb 100%);
            position: relative;
            overflow: hidden;
            flex-shrink: 0;
        }

        .thumb::before {
            content: "";
            position: absolute;
            inset: 9px;
            border-radius: 8px;
            background: linear-gradient(135deg, rgba(34,113,177,0.9), rgba(34,113,177,0.2));
        }

        .thumb.video::before {
            background: linear-gradient(135deg, rgba(67, 160, 71, 0.9), rgba(67, 160, 71, 0.25));
        }

        .thumb.doc::before {
            background: linear-gradient(135deg, rgba(166, 132, 0, 0.9), rgba(166, 132, 0, 0.2));
        }

        .file-name {
            font-weight: 600;
            color: var(--text);
        }

        .meta {
            color: var(--muted);
            font-size: 12px;
            margin-top: 4px;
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
            color: var(--neutral);
        }

        .media-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-top: 20px;
        }

        .media-card {
            background: var(--panel);
            border: 1px solid var(--border);
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 1px 2px var(--shadow);
        }

        .media-preview {
            height: 160px;
            background: linear-gradient(135deg, #edf5ff, #f8f9fb);
            border-bottom: 1px solid var(--border);
            position: relative;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .media-preview img {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .media-preview .placeholder {
            position: relative;
            z-index: 1;
            display: grid;
            place-items: center;
            width: 58px;
            height: 58px;
            border-radius: 50%;
            background: rgba(34, 113, 177, 0.14);
            color: var(--accent);
            font-size: 12px;
            font-weight: 700;
        }

        .media-preview::before {
            content: "";
            position: absolute;
            inset: 24px 32px;
            border-radius: 12px;
            background: linear-gradient(135deg, rgba(34,113,177,0.18), rgba(34,113,177,0.04));
        }

        .media-preview::after {
            content: "";
            position: absolute;
            width: 52px;
            height: 52px;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            border-radius: 50%;
            background: rgba(34,113,177,0.12);
        }

        .media-card:nth-child(2n) .media-preview {
            background: linear-gradient(135deg, #f8f5ff, #f9fafb);
        }

        .media-card:nth-child(2n) .media-preview::before {
            background: linear-gradient(135deg, rgba(118, 92, 255, 0.16), rgba(118, 92, 255, 0.04));
        }

        .media-card:nth-child(3n) .media-preview {
            background: linear-gradient(135deg, #f5fff8, #f9fafb);
        }

        .media-card:nth-child(3n) .media-preview::before {
            background: linear-gradient(135deg, rgba(1, 151, 95, 0.14), rgba(1, 151, 95, 0.04));
        }

        .media-info {
            padding: 14px;
        }

        .media-file-name {
            margin: 0;
            font-size: 15px;
            font-weight: 700;
        }

        .media-meta {
            margin: 8px 0 0;
            font-size: 12px;
            color: var(--muted);
        }

        .media-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 12px;
        }

        .library-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
            margin-bottom: 16px;
        }

        .library-toolbar .section-title { margin: 0; }

        .library-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 16px;
        }

        .library-card {
            min-width: 0;
            overflow: hidden;
            border: 1px solid var(--border);
            border-radius: 12px;
            background: #fff;
            box-shadow: 0 1px 2px var(--shadow);
        }

        .library-card-preview {
            position: relative;
            display: grid;
            min-height: 170px;
            place-items: center;
            overflow: hidden;
            background: #f0f3f6;
        }

        .library-card-preview img {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .library-file-icon {
            display: grid;
            width: 64px;
            height: 76px;
            place-items: center;
            border: 1px solid #d5dbe1;
            border-radius: 9px;
            background: #fff;
            color: var(--accent);
            font-size: 12px;
            font-weight: 700;
            box-shadow: 0 3px 12px rgba(0, 0, 0, 0.06);
        }

        .library-status {
            position: absolute;
            top: 10px;
            right: 10px;
        }

        .library-card-body {
            display: grid;
            gap: 7px;
            padding: 14px;
        }

        .library-card-title {
            overflow: hidden;
            margin: 0;
            font-size: 14px;
            font-weight: 700;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .library-card-filename,
        .library-card-meta {
            overflow: hidden;
            margin: 0;
            color: var(--muted);
            font-size: 12px;
            text-overflow: ellipsis;
            white-space: nowrap;
        }

        .library-card-actions {
            display: flex;
            gap: 8px;
            padding: 0 14px 14px;
        }

        .library-card-actions .button {
            flex: 1;
            min-width: 0;
            padding: 0 9px;
            font-size: 12px;
        }

        .empty-library {
            padding: 48px 20px;
            border: 1px dashed var(--border);
            border-radius: 12px;
            color: var(--muted);
            text-align: center;
            background: #fff;
        }

        .mini-tag {
            display: inline-flex;
            align-items: center;
            height: 24px;
            padding: 0 8px;
            border-radius: 999px;
            background: rgba(34, 113, 177, 0.08);
            color: var(--accent);
            font-size: 11px;
            font-weight: 700;
        }

        .icon-button {
            border: 1px solid var(--border);
            background: #fff;
            color: var(--text);
            border-radius: 8px;
            padding: 6px 10px;
            font-size: 12px;
            cursor: pointer;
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
            .layout {
                grid-template-columns: 1fr;
            }

            .sidebar {
                padding-bottom: 8px;
            }

            .summary,
            .media-grid,
            .library-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 720px) {
            .summary,
            .media-grid,
            .library-grid {
                grid-template-columns: 1fr;
            }

            .content {
                padding: 16px;
            }

            .topbar,
            .panel-header {
                flex-direction: column;
                align-items: flex-start;
            }

            .upload-panel { grid-template-columns: 1fr; }
            .upload-panel .file-input { grid-column: auto; }
        }
    </style>
</head>
<body>
<c:url value="/main" var="mainUrl"/>
<c:url value="/media" var="mediaUrl"/>
<c:url value="/media/upload" var="uploadUrl"/>

<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${pageContext.request.contextPath}/main" style="color: inherit; text-decoration: none;"><c:out value="${systemName}"/></a></h1>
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
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-media">
                    <span>미디어</span><span class="menu-chevron" aria-hidden="true"></span>
                </button>
                <ul class="menu-submenu" id="menu-media">
                    <li><a class="menu-leaf active" href="${pageContext.request.contextPath}/media" aria-current="page">미디어 라이브러리</a></li>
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
                <h2 class="page-title">미디어 라이브러리</h2>
                <p class="page-desc">페이지와 게시글에 사용할 이미지·영상·문서를 찾아보고 관리합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${mainUrl}">대시보드로 이동</a>
            </div>
        </div>

        <c:if test="${not empty message}">
            <div class="notice"><c:out value="${message}" /></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="notice error"><c:out value="${error}" /></div>
        </c:if>

        <section class="summary">
            <div class="card">
                <p class="stat-label">전체 파일</p>
                <p class="stat-value">${totalFiles}</p>
                <p class="stat-note">라이브러리 누적 수</p>
            </div>
            <div class="card">
                <p class="stat-label">이미지</p>
                <p class="stat-value">${imageFiles}</p>
                <p class="stat-note">메인 배너 및 썸네일</p>
            </div>
            <div class="card">
                <p class="stat-label">동영상</p>
                <p class="stat-value">${videoFiles}</p>
                <p class="stat-note">홍보 및 소개 영상</p>
            </div>
            <div class="card">
                <p class="stat-label">문서</p>
                <p class="stat-value">${documentFiles}</p>
                <p class="stat-note">설명자료 및 자료집</p>
            </div>
        </section>

        <section class="card">
            <div class="panel-header">
                <div>
                    <h3 class="section-title">콘텐츠 미디어 추가</h3>
                    <p class="section-desc">여러 파일을 업로드한 뒤, 페이지나 게시글 편집 화면에서 선택해 사용할 수 있습니다.</p>
                </div>
            </div>

            <form id="upload-form" class="upload-panel" action="${uploadUrl}" method="post" enctype="multipart/form-data">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                <input class="file-input" type="file" name="files" multiple required accept="image/*,video/*,.pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt" aria-label="업로드 파일" />
                <input type="text" name="title" placeholder="제목 (선택)" aria-label="미디어 제목" />
                <input type="text" name="altText" placeholder="대체 텍스트 (선택)" aria-label="대체 텍스트" />
                <input type="text" name="tags" placeholder="태그 (선택)" aria-label="태그" />
                <input type="text" name="description" placeholder="설명 (선택)" aria-label="설명" />
                <select name="status" aria-label="공개 상태">
                    <option value="공개">공개</option>
                    <option value="비공개">비공개</option>
                    <option value="보류">보류</option>
                    <option value="검토">검토</option>
                </select>
                <button class="button primary" type="submit">파일 업로드</button>
            </form>

            <form class="filters" action="${mediaUrl}" method="get">
                <input type="hidden" name="sortOrder" value="${sortOrder}" />
                <div class="search-box">
                    <input type="text" name="query" value="${query}" placeholder="파일명 또는 제목 검색" aria-label="파일 검색" />
                </div>
                <select name="fileType" aria-label="미디어 유형">
                    <option value="">모든 유형</option>
                    <option value="이미지" ${fileType == '이미지' ? 'selected' : ''}>이미지</option>
                    <option value="동영상" ${fileType == '동영상' ? 'selected' : ''}>동영상</option>
                    <option value="문서" ${fileType == '문서' ? 'selected' : ''}>문서</option>
                </select>
                <select name="status" aria-label="업로드 상태">
                    <option value="">모든 상태</option>
                    <option value="공개" ${status == '공개' ? 'selected' : ''}>공개</option>
                    <option value="비공개" ${status == '비공개' ? 'selected' : ''}>비공개</option>
                    <option value="보류" ${status == '보류' ? 'selected' : ''}>보류</option>
                    <option value="검토" ${status == '검토' ? 'selected' : ''}>검토</option>
                </select>
                <button class="button primary" type="submit">검색</button>
                <div class="filter-actions">
                    <button class="button" type="submit" name="nextSortOrder" value="${sortOrder == 'latest' ? 'oldest' : 'latest'}">
                        정렬: ${sortOrder == 'latest' ? '최신순' : '과거순'}
                    </button>
                </div>
            </form>
            <div class="library-toolbar">
                <div>
                    <h3 class="section-title">미디어 둘러보기</h3>
                    <p class="section-desc">미디어를 미리보고 상세 정보를 편집할 수 있습니다.</p>
                </div>
                <span class="mini-tag">검색 결과 <c:out value="${fn:length(mediaItems)}"/>개</span>
            </div>
            <c:choose>
                <c:when test="${empty mediaItems}">
                    <div class="empty-library">
                        <strong>표시할 미디어가 없습니다.</strong>
                        <p>파일을 업로드하거나 검색·필터 조건을 변경해 보세요.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="library-grid">
                        <c:forEach items="${mediaItems}" var="item">
                            <article class="library-card">
                                <div class="library-card-preview">
                                    <c:choose>
                                        <c:when test="${item.fileType == '이미지'}">
                                            <img src="<c:out value='${not empty item.thumbnailUrl ? item.thumbnailUrl : item.fileUrl}'/>"
                                                 alt="<c:out value='${item.altText}'/>"
                                                 loading="lazy"
                                                 onerror="this.style.display='none'">
                                        </c:when>
                                        <c:otherwise>
                                            <span class="library-file-icon">
                                                <c:choose>
                                                    <c:when test="${item.fileType == '동영상'}">VIDEO</c:when>
                                                    <c:otherwise>DOC</c:otherwise>
                                                </c:choose>
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                    <span class="badge ${item.statusCssClass} library-status"><c:out value="${item.status}"/></span>
                                </div>
                                <div class="library-card-body">
                                    <h4 class="library-card-title"><c:out value="${not empty item.title ? item.title : item.originalFilename}"/></h4>
                                    <p class="library-card-filename" title="<c:out value='${item.originalFilename}'/>"><c:out value="${item.originalFilename}"/></p>
                                    <p class="library-card-meta">
                                        <c:out value="${item.fileType}"/> · <c:out value="${item.fileSizeDisplay}"/> · <c:out value="${item.uploadedAtDisplay}"/>
                                    </p>
                                </div>
                                <div class="library-card-actions">
                                    <a class="button" href="${pageContext.request.contextPath}${item.fileUrl}"
                                       target="_blank" rel="noopener">미리보기</a>
                                    <a class="button" href="${pageContext.request.contextPath}/media/${item.id}/edit">상세</a>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>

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
