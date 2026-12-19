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
        .trend-change { color: var(--muted); font-size: 12px; font-weight: 700; }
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
                <p class="page-desc">방문 현황과 유입 분석을 확인합니다.</p>
            </div>
            <div class="toolbar">
                <a class="button" href="${pageContext.request.contextPath}/main">대시보드</a>
            </div>
        </div>

        <div class="period-bar" aria-label="조회 기간">
            <div class="period-group">
                <button class="period-button active" type="button" data-period="week">7일</button>
                <button class="period-button" type="button" data-period="month">30일</button>
            </div>
            <div class="date-range" id="dateRange"><c:out value="${weekDateRange}"/></div>
        </div>

        <section class="visitor-summary" aria-label="방문자 요약">
            <article class="visitor-card">
                <div class="visitor-card-head"><span>방문자</span><span class="trend-change"><c:out value="${visitorChange}"/></span></div>
                <p class="visitor-value"><c:out value="${todayVisitors}"/></p>
                <p class="visitor-note">오늘 기준 세션 방문자</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>페이지뷰</span><span class="trend-change"><c:out value="${pageViewChange}"/></span></div>
                <p class="visitor-value"><c:out value="${todayPageViews}"/></p>
                <p class="visitor-note">오늘 기록된 콘텐츠 조회</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>평균 체류시간</span></div>
                <p class="visitor-value">미집계</p>
                <p class="visitor-note">체류 이벤트 수집은 추후 구현 예정</p>
            </article>
            <article class="visitor-card">
                <div class="visitor-card-head"><span>이탈률</span></div>
                <p class="visitor-value">미집계</p>
                <p class="visitor-note">세션 분석은 추후 구현 예정</p>
            </article>
        </section>

        <section class="chart-card">
            <div class="section-heading">
                <div><h3>일별 방문 추이</h3><p id="chartDescription">최근 7일 방문자 수</p></div>
                <div class="chart-legend"><span class="legend-dot"></span><span>방문자</span></div>
            </div>
            <svg id="visitorChart" class="line-chart" viewBox="0 0 900 280" role="img" aria-label="일별 방문자 추이"></svg>
        </section>

        <section class="analytics-grid" aria-label="유입 경로 및 기기 분석">
            <div class="breakdown-card">
                <div class="section-heading">
                    <div><h3>유입 경로</h3><p>화면 예시 · 실제 데이터 미연동</p></div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>검색 엔진</strong><span>검색 유입</span></div>
                    <div class="progress-track"><span style="width:42.6%;background:#2271b1;"></span></div>
                    <div class="progress-percent">42.6%</div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>직접 방문</strong><span>주소 또는 즐겨찾기</span></div>
                    <div class="progress-track"><span style="width:28.4%;background:#00a32a;"></span></div>
                    <div class="progress-percent">28.4%</div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>외부 링크</strong><span>SNS 및 타 사이트</span></div>
                    <div class="progress-track"><span style="width:18.2%;background:#dba617;"></span></div>
                    <div class="progress-percent">18.2%</div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>기타</strong><span>내부/알 수 없는 유입</span></div>
                    <div class="progress-track"><span style="width:10.8%;background:#8c8f94;"></span></div>
                    <div class="progress-percent">10.8%</div>
                </div>
            </div>

            <div class="breakdown-card">
                <div class="section-heading">
                    <div><h3>기기 유형</h3><p>화면 예시 · 실제 데이터 미연동</p></div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>모바일</strong><span>전화 · 태블릿</span></div>
                    <div class="progress-track"><span style="width:58.4%;background:#2271b1;"></span></div>
                    <div class="progress-percent">58.4%</div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>데스크톱</strong><span>PC 브라우저</span></div>
                    <div class="progress-track"><span style="width:36.1%;background:#00a32a;"></span></div>
                    <div class="progress-percent">36.1%</div>
                </div>
                <div class="progress-row">
                    <div class="progress-name"><strong>태블릿</strong><span>터치 기기</span></div>
                    <div class="progress-track"><span style="width:5.5%;background:#dba617;"></span></div>
                    <div class="progress-percent">5.5%</div>
                </div>
            </div>
        </section>

        <section class="analytics-grid" aria-label="시간대별 방문 및 인기 페이지">
            <div class="breakdown-card">
                <div class="section-heading">
                    <div><h3>시간대별 방문</h3><p>화면 예시 · 실제 데이터 미연동</p></div>
                </div>
                <div class="hourly-chart" aria-label="시간대별 방문 막대 그래프">
                    <span class="hour-bar" style="height:8%;" title="00시"></span>
                    <span class="hour-bar" style="height:5%;" title="01시"></span>
                    <span class="hour-bar" style="height:4%;" title="02시"></span>
                    <span class="hour-bar" style="height:3%;" title="03시"></span>
                    <span class="hour-bar" style="height:4%;" title="04시"></span>
                    <span class="hour-bar" style="height:7%;" title="05시"></span>
                    <span class="hour-bar" style="height:11%;" title="06시"></span>
                    <span class="hour-bar" style="height:18%;" title="07시"></span>
                    <span class="hour-bar" style="height:26%;" title="08시"></span>
                    <span class="hour-bar" style="height:38%;" title="09시"></span>
                    <span class="hour-bar" style="height:46%;" title="10시"></span>
                    <span class="hour-bar" style="height:52%;" title="11시"></span>
                    <span class="hour-bar" style="height:49%;" title="12시"></span>
                    <span class="hour-bar" style="height:58%;" title="13시"></span>
                    <span class="hour-bar" style="height:64%;" title="14시"></span>
                    <span class="hour-bar" style="height:71%;" title="15시"></span>
                    <span class="hour-bar" style="height:68%;" title="16시"></span>
                    <span class="hour-bar" style="height:76%;" title="17시"></span>
                    <span class="hour-bar" style="height:69%;" title="18시"></span>
                    <span class="hour-bar" style="height:61%;" title="19시"></span>
                    <span class="hour-bar" style="height:54%;" title="20시"></span>
                    <span class="hour-bar" style="height:43%;" title="21시"></span>
                    <span class="hour-bar" style="height:31%;" title="22시"></span>
                    <span class="hour-bar" style="height:17%;" title="23시"></span>
                </div>
            </div>

            <div class="table-card">
                <div class="section-heading">
                    <div><h3>인기 페이지</h3><p>화면 예시 · 실제 데이터 미연동</p></div>
                </div>
                <table class="table">
                    <thead><tr><th>페이지</th><th>조회수</th><th>비중</th></tr></thead>
                    <tbody>
                    <tr>
                        <td><span class="path-cell">홈</span><br><small style="color:var(--muted)">/</small></td>
                        <td>984</td>
                        <td>28.7%</td>
                    </tr>
                    <tr>
                        <td><span class="path-cell">공지사항</span><br><small style="color:var(--muted)">/notice</small></td>
                        <td>742</td>
                        <td>21.6%</td>
                    </tr>
                    <tr>
                        <td><span class="path-cell">CMS 소개</span><br><small style="color:var(--muted)">/posts/1</small></td>
                        <td>518</td>
                        <td>15.1%</td>
                    </tr>
                    <tr>
                        <td><span class="path-cell">이용 안내</span><br><small style="color:var(--muted)">/posts/2</small></td>
                        <td>394</td>
                        <td>11.5%</td>
                    </tr>
                    <tr>
                        <td><span class="path-cell">문의하기</span><br><small style="color:var(--muted)">/contact</small></td>
                        <td>286</td>
                        <td>8.3%</td>
                    </tr>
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

    var dailyData = {
        week: {
            labels: [
                <c:forEach items="${dailyVisitorLabels}" var="label" varStatus="status">"<c:out value='${label}'/>"<c:if test="${!status.last}">,</c:if></c:forEach>
            ],
            values: [
                <c:forEach items="${dailyVisitorValues}" var="value" varStatus="status">${value}<c:if test="${!status.last}">,</c:if></c:forEach>
            ],
            dateRange: "<c:out value='${weekDateRange}'/>"
        },
        month: {
            labels: [
                <c:forEach items="${monthlyVisitorLabels}" var="label" varStatus="status">"<c:out value='${label}'/>"<c:if test="${!status.last}">,</c:if></c:forEach>
            ],
            values: [
                <c:forEach items="${monthlyVisitorValues}" var="value" varStatus="status">${value}<c:if test="${!status.last}">,</c:if></c:forEach>
            ],
            dateRange: "<c:out value='${monthDateRange}'/>"
        }
    };

    var chart = document.getElementById("visitorChart");
    var dateRange = document.getElementById("dateRange");
    var chartDescription = document.getElementById("chartDescription");

    function svgElement(name, attributes, text) {
        var element = document.createElementNS("http://www.w3.org/2000/svg", name);
        Object.keys(attributes).forEach(function (key) {
            element.setAttribute(key, attributes[key]);
        });
        if (text !== undefined) {
            element.textContent = text;
        }
        return element;
    }

    function renderDailyChart(period) {
        var data = dailyData[period];
        var width = 900;
        var height = 280;
        var left = 48;
        var right = 30;
        var top = 30;
        var bottom = 58;
        var plotWidth = width - left - right;
        var plotHeight = height - top - bottom;
        var minValue = Math.floor(Math.min.apply(null, data.values) / 200) * 200;
        var maxValue = Math.ceil(Math.max.apply(null, data.values) / 200) * 200;
        if (minValue === maxValue) {
            maxValue += 200;
        }
        var valueRange = maxValue - minValue;

        chart.replaceChildren();

        for (var i = 0; i <= 4; i++) {
            var y = top + (plotHeight * i / 4);
            var value = Math.round(maxValue - (valueRange * i / 4));
            chart.appendChild(svgElement("line", {
                class: "chart-grid",
                x1: left,
                y1: y,
                x2: width - right,
                y2: y
            }));
            chart.appendChild(svgElement("text", {
                class: "chart-label",
                x: 8,
                y: y + 4
            }, value.toLocaleString()));
        }

        var points = [];
        data.values.forEach(function (value, index) {
            var x = data.values.length === 1
                ? left + plotWidth / 2
                : left + (plotWidth * index / (data.values.length - 1));
            var y = top + ((maxValue - value) / valueRange * plotHeight);
            points.push([x, y]);
        });

        var linePoints = points.map(function (point) {
            return point[0] + "," + point[1];
        }).join(" ");

        var areaPath = "M" + points[0][0] + "," + (top + plotHeight)
            + " L" + points.map(function (point) { return point[0] + "," + point[1]; }).join(" L")
            + " L" + points[points.length - 1][0] + "," + (top + plotHeight) + " Z";
        chart.appendChild(svgElement("path", { class: "chart-area", d: areaPath }));
        chart.appendChild(svgElement("polyline", { class: "chart-line", points: linePoints }));

        points.forEach(function (point, index) {
            var pointElement = svgElement("circle", {
                class: "chart-point",
                cx: point[0],
                cy: point[1],
                r: 5
            });
            var title = svgElement("title", {}, data.labels[index] + ": " + data.values[index].toLocaleString() + "명");
            pointElement.appendChild(title);
            chart.appendChild(pointElement);

            if (period === "week" || index % 2 === 0 || index === data.labels.length - 1) {
                chart.appendChild(svgElement("text", {
                    class: "chart-label",
                    x: point[0],
                    y: height - 18,
                    "text-anchor": "middle"
                }, data.labels[index]));
            }
        });

        dateRange.textContent = data.dateRange;
        chartDescription.textContent = period === "week" ? "최근 7일 방문자 수" : "최근 30일 방문자 수";
        chart.setAttribute("aria-label", period === "week" ? "최근 7일 일별 방문자 추이" : "최근 30일 일별 방문자 추이");
    }

    document.querySelectorAll(".period-button").forEach(function (button) {
        button.addEventListener("click", function () {
            document.querySelectorAll(".period-button").forEach(function (item) { item.classList.remove("active"); });
            button.classList.add("active");
            renderDailyChart(button.getAttribute("data-period"));
        });
    });

    renderDailyChart("week");
</script>
</body>
</html>
