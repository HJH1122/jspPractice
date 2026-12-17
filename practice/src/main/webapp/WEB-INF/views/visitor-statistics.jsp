<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>방문자 통계</title>
    <link rel="stylesheet" type="text/css" href="${pageContext.request.contextPath}/css/common.css">
    <style>
        .menu-group-toggle {
            display: flex;
            width: 100%;
            align-items: center;
            justify-content: space-between;
            padding: 12px 24px;
            border: 0;
            border-left: 4px solid transparent;
            background: transparent;
            color: rgba(255,255,255,.82);
            font: inherit;
            font-size: 14px;
            text-align: left;
            cursor: pointer;
        }
        .menu-group-toggle:hover,
        .menu-group-toggle[aria-expanded="true"] { color: #fff; }
        .menu-chevron {
            width: 8px;
            height: 8px;
            border-right: 1px solid currentColor;
            border-bottom: 1px solid currentColor;
            transform: rotate(45deg);
        }
        .menu-group-toggle[aria-expanded="true"] .menu-chevron { transform: rotate(225deg); }
        .menu-submenu { list-style: none; margin: 4px 0 8px; padding: 0; }
        .menu-submenu[hidden] { display: none; }
        .menu-leaf {
            display: block;
            margin: 2px 10px 2px 20px;
            padding: 10px 14px;
            border-radius: 6px;
            color: rgba(255,255,255,.76);
            font-size: 13px;
        }
        .menu-leaf:hover { background: rgba(255,255,255,.06); color: #fff; }
        .menu-leaf.active { background: var(--accent); color: #fff; }

        .period-bar {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 16px;
        }
        .period-group {
            display: inline-flex;
            border: 1px solid var(--border);
            border-radius: 8px;
            overflow: hidden;
            background: #fff;
        }
        .period-button {
            min-width: 64px;
            height: 38px;
            border: 0;
            border-right: 1px solid var(--border);
            background: #fff;
            color: var(--muted);
            font-size: 13px;
            cursor: pointer;
        }
        .period-button:last-child { border-right: 0; }
        .period-button.active { background: var(--accent-soft); color: var(--accent); font-weight: 700; }
        .date-range {
            height: 38px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 0 12px;
            border: 1px solid var(--border);
            border-radius: 8px;
            background: #fff;
            color: var(--muted);
            font-size: 13px;
        }

        .visitor-summary {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 16px;
        }
        .visitor-card {
            position: relative;
            min-height: 118px;
            background: #fff;
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 18px 20px;
        }
        .visitor-card-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            color: var(--muted);
            font-size: 13px;
        }
        .trend-up { color: var(--success); font-size: 12px; font-weight: 700; }
        .trend-down { color: var(--danger); font-size: 12px; font-weight: 700; }
        .visitor-value {
            margin: 12px 0 4px;
            font-size: 28px;
            line-height: 1;
            font-weight: 750;
        }
        .visitor-note { color: var(--muted); font-size: 12px; }

        .chart-card,
        .breakdown-card {
            background: #fff;
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 20px;
        }
        .chart-card { margin-bottom: 16px; }
        .section-heading {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
        }
        .section-heading h3 { margin: 0; font-size: 16px; }
        .section-heading p { margin: 6px 0 0; color: var(--muted); font-size: 12px; }
        .chart-legend {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--muted);
            font-size: 12px;
        }
        .legend-dot { width: 9px; height: 9px; border-radius: 50%; background: var(--accent); }

        .line-chart {
            width: 100%;
            height: 280px;
            display: block;
            margin-top: 14px;
        }
        .chart-grid { stroke: #e8eaec; stroke-width: 1; }
        .chart-area { fill: rgba(34,113,177,.09); }
        .chart-line { fill: none; stroke: var(--accent); stroke-width: 3; stroke-linecap: round; stroke-linejoin: round; }
        .chart-point { fill: #fff; stroke: var(--accent); stroke-width: 3; }
        .chart-label { fill: var(--muted); font-size: 11px; }

        .analytics-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
            margin-bottom: 16px;
        }
        .progress-row {
            display: grid;
            grid-template-columns: 116px 1fr 54px;
            align-items: center;
            gap: 12px;
            margin-top: 16px;
            font-size: 13px;
        }
        .progress-name strong { display: block; }
        .progress-name span { color: var(--muted); font-size: 11px; }
        .progress-track { height: 8px; overflow: hidden; border-radius: 999px; background: #edf0f2; }
        .progress-track span { display: block; height: 100%; border-radius: 999px; }
        .progress-percent { text-align: right; font-weight: 700; }

        .hourly-chart {
            height: 150px;
            display: flex;
            align-items: flex-end;
            gap: 5px;
            margin-top: 18px;
            border-bottom: 1px solid var(--border);
        }
        .hour-bar {
            min-width: 6px;
            flex: 1;
            max-width: 18px;
            border-radius: 4px 4px 0 0;
            background: linear-gradient(180deg, #2271b1, #72a8d2);
        }

        .table-card { background: #fff; border: 1px solid var(--border); border-radius: 12px; padding: 20px; }
        .table { margin-top: 14px; }
        .path-cell { color: var(--accent); font-weight: 600; }

        @media (max-width: 1100px) {
            .visitor-summary { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .analytics-grid { grid-template-columns: 1fr; }
        }
        @media (max-width: 720px) {
            .visitor-summary { grid-template-columns: 1fr; }
            .topbar { align-items: flex-start; }
            .period-bar { align-items: stretch; flex-direction: column; }
            .period-group { width: 100%; }
            .period-button { flex: 1; }
            .progress-row { grid-template-columns: 96px 1fr 48px; }
        }
    </style>
</head>
<body>
<div class="layout">
    <aside class="sidebar">
        <div class="brand">
            <h1 class="brand-title"><a href="${pageContext.request.contextPath}/main" style="color:inherit;text-decoration:none;">CMS 관리자</a></h1>
            <p class="brand-subtitle">WordPress 스타일 관리 화면</p>
        </div>
        <nav class="menu" aria-label="관리 메뉴">
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-content"><span>콘텐츠</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-content" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/pages">페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/posts">게시글</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/categories">카테고리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/tags">태그</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/comments">댓글</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-media"><span>미디어</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-media" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media">미디어 라이브러리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/media/files">파일 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-site"><span>사이트</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-site" hidden>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/management">사이트 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/main-page">메인 페이지</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/menu">메뉴 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/banner">배너 관리</a></li>
                    <li><a class="menu-leaf" href="${pageContext.request.contextPath}/site/popup">팝업 관리</a></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="true" aria-controls="menu-statistics"><span>통계</span><span class="menu-chevron"></span></button>
                <ul class="menu-submenu" id="menu-statistics">
                    <li><a class="menu-leaf active" href="${pageContext.request.contextPath}/statistics/visitors" aria-current="page">방문자 통계</a></li>
                    <li><span class="menu-leaf">콘텐츠 통계</span></li>
                </ul>
            </div>
            <div class="menu-group">
                <button class="menu-group-toggle" type="button" aria-expanded="false" aria-controls="menu-settings"><span>설정</span><span class="menu-chevron"></span></button>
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
                <h2 class="page-title">방문자 통계</h2>
                <p class="page-desc">기간별 방문 수와 유입 경로를 확인합니다.</p>
            </div>
            <div class="toolbar">
                <button class="button" type="button" id="exportButton">CSV 내보내기</button>
                <a class="button" href="${pageContext.request.contextPath}/main">대시보드</a>
            </div>
        </div>

        <div class="period-bar" aria-label="조회 기간">
            <div class="period-group">
                <button class="period-button" type="button" data-period="today">오늘</button>
                <button class="period-button active" type="button" data-period="week">7일</button>
                <button class="period-button" type="button" data-period="month">30일</button>
                <button class="period-button" type="button" data-period="custom">기간 선택</button>
            </div>
            <div class="date-range"><span>2026-12-11</span><span>~</span><span>2026-12-17</span></div>
        </div>

        <section class="visitor-summary" aria-label="방문자 요약">
            <article class="visitor-card">
                <div class="visitor-card-head"><span>방문자</span><span class="trend-up">▲ 12.4%</span></div>
                <p class="visitor-value"><c:out value="${todayVisitors}"/></p>
                <p class="visitor-note">오늘 기준 순 방문자</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>페이지뷰</span><span class="trend-up">▲ 8.7%</span></div>
                <p class="visitor-value"><c:out value="${todayPageViews}"/></p>
                <p class="visitor-note">방문 1회당 2.67회 조회</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>평균 체류시간</span><span class="trend-up">▲ 1.2%</span></div>
                <p class="visitor-value"><c:out value="${todayAverageStay}"/></p>
                <p class="visitor-note">세션당 평균 체류시간</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>이탈률</span><span class="trend-down">▼ 3.5%</span></div>
                <p class="visitor-value"><c:out value="${todayBounceRate}"/>%</p>
                <p class="visitor-note">첫 페이지에서 종료된 비율</p>
            </article>
        </section>

        <section class="chart-card">
            <div class="section-heading">
                <div><h3>일별 방문 추이</h3><p>최근 7일 방문자 수와 페이지 조회 수</p></div>
                <div class="chart-legend"><span class="legend-dot"></span><span>방문자</span></div>
            </div>
            <svg class="line-chart" viewBox="0 0 900 280" role="img" aria-label="최근 7일 방문자 추이">
                <line class="chart-grid" x1="48" y1="30" x2="870" y2="30"/>
                <line class="chart-grid" x1="48" y1="78" x2="870" y2="78"/>
                <line class="chart-grid" x1="48" y1="126" x2="870" y2="126"/>
                <line class="chart-grid" x1="48" y1="174" x2="870" y2="174"/>
                <line class="chart-grid" x1="48" y1="222" x2="870" y2="222"/>
                <text class="chart-label" x="12" y="34">1,400</text>
                <text class="chart-label" x="20" y="82">1,200</text>
                <text class="chart-label" x="20" y="130">1,000</text>
                <text class="chart-label" x="28" y="178">800</text>
                <text class="chart-label" x="28" y="226">600</text>
                <path class="chart-area" d="M48,187 C122,174 170,137 185,157 C256,194 286,148 322,131 C392,82 420,102 459,112 C530,136 560,79 596,91 C668,122 698,58 733,66 C798,78 820,85 870,96 L870,222 L48,222 Z"/>
                <polyline class="chart-line" points="48,187 185,157 322,131 459,112 596,91 733,66 870,96"/>
                <circle class="chart-point" cx="48" cy="187" r="5"/><circle class="chart-point" cx="185" cy="157" r="5"/>
                <circle class="chart-point" cx="322" cy="131" r="5"/><circle class="chart-point" cx="459" cy="112" r="5"/>
                <circle class="chart-point" cx="596" cy="91" r="5"/><circle class="chart-point" cx="733" cy="66" r="5"/>
                <circle class="chart-point" cx="870" cy="96" r="5"/>
                <text class="chart-label" x="40" y="250">12/11</text><text class="chart-label" x="177" y="250">12/12</text>
                <text class="chart-label" x="314" y="250">12/13</text><text class="chart-label" x="451" y="250">12/14</text>
                <text class="chart-label" x="588" y="250">12/15</text><text class="chart-label" x="725" y="250">12/16</text>
                <text class="chart-label" x="862" y="250">12/17</text>
            </svg>
        </section>

        <section class="analytics-grid">
            <div class="breakdown-card">
                <div class="section-heading"><div><h3>유입 경로</h3><p>방문자의 주요 유입 채널</p></div></div>
                <c:forEach items="${trafficSources}" var="item">
                    <div class="progress-row">
                        <div class="progress-name"><strong><c:out value="${item.name}"/></strong><span><c:out value="${item.desc}"/></span></div>
                        <div class="progress-track"><span style="width:<c:out value='${item.percent}'/>%;background:<c:out value='${item.color}'/>;"></span></div>
                        <div class="progress-percent"><c:out value="${item.percent}"/>%</div>
                    </div>
                </c:forEach>
            </div>
            <div class="breakdown-card">
                <div class="section-heading"><div><h3>기기 유형</h3><p>접속 환경별 방문 비중</p></div></div>
                <c:forEach items="${deviceStats}" var="item">
                    <div class="progress-row">
                        <div class="progress-name"><strong><c:out value="${item.name}"/></strong><span><c:out value="${item.desc}"/></span></div>
                        <div class="progress-track"><span style="width:<c:out value='${item.percent}'/>%;background:<c:out value='${item.color}'/>;"></span></div>
                        <div class="progress-percent"><c:out value="${item.percent}"/>%</div>
                    </div>
                </c:forEach>
            </div>
        </section>

        <section class="analytics-grid">
            <div class="breakdown-card">
                <div class="section-heading"><div><h3>시간대별 방문</h3><p>오늘 접속이 집중된 시간</p></div></div>
                <div class="hourly-chart" aria-label="시간대별 방문 막대 그래프">
                    <c:forEach items="${hourlyStats}" var="item">
                        <span class="hour-bar" style="height:<c:out value='${item.value}'/>%;" title="<c:out value='${item.hour}'/>시"></span>
                    </c:forEach>
                </div>
            </div>
            <div class="table-card">
                <div class="section-heading"><div><h3>인기 페이지</h3><p>조회수가 많은 페이지</p></div></div>
                <table class="table">
                    <thead><tr><th>페이지</th><th>조회수</th><th>비중</th></tr></thead>
                    <tbody>
                    <c:forEach items="${popularPages}" var="item">
                        <tr>
                            <td><span class="path-cell"><c:out value="${item.title}"/></span><br><small style="color:var(--muted)"><c:out value="${item.path}"/></small></td>
                            <td><c:out value="${item.views}"/></td>
                            <td><c:out value="${item.percent}"/>%</td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </main>
</div>

<script>
    document.querySelectorAll(".menu-group-toggle").forEach(function (toggle) {
        toggle.addEventListener("click", function () {
            var submenu = document.getElementById(toggle.getAttribute("aria-controls"));
            var expanded = toggle.getAttribute("aria-expanded") === "true";
            toggle.setAttribute("aria-expanded", String(!expanded));
            submenu.hidden = expanded;
        });
    });
    document.querySelectorAll(".period-button").forEach(function (button) {
        button.addEventListener("click", function () {
            document.querySelectorAll(".period-button").forEach(function (item) { item.classList.remove("active"); });
            button.classList.add("active");
        });
    });
    document.getElementById("exportButton").addEventListener("click", function () {
        window.alert("방문자 통계 CSV 내보내기 UI 데모입니다.");
    });
</script>
</body>
</html>
