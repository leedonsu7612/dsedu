<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>dsedu 관리자 대시보드</title>
    <script src="https://d3js.org/d3.v7.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }

        .layout-wrapper { display: flex; min-height: 100vh; }

        /* 좌측 사이드바 메뉴 */
        .left-sidebar {
            width: 240px;
            background: #1e293b;
            color: #fff;
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            display: flex;
            flex-direction: column;
            z-index: 100;
        }
        .sidebar-brand {
            padding: 18px 20px;
            font-size: 17px;
            font-weight: bold;
            background: #0f172a;
            border-bottom: 1px solid #334155;
            letter-spacing: 0.5px;
        }
        .sidebar-menu {
            list-style: none;
            margin: 0;
            padding: 12px 10px;
            flex: 1;
            overflow-y: auto;
        }
        .sidebar-menu li { margin-bottom: 4px; }
        .sidebar-menu a {
            display: block;
            padding: 11px 14px;
            color: #cbd5e1;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
            border-radius: 6px;
            transition: background 0.15s, color 0.15s;
        }
        .sidebar-menu a:hover { background: #334155; color: #fff; }
        .sidebar-menu a.active { background: #2563eb; color: #fff; }
        .sidebar-footer {
            padding: 14px 16px;
            border-top: 1px solid #334155;
        }
        .sidebar-footer a {
            display: block;
            text-align: center;
            padding: 8px 12px;
            background: #ef4444;
            color: #fff;
            text-decoration: none;
            border-radius: 6px;
            font-size: 13px;
            font-weight: bold;
        }
        .sidebar-footer a:hover { background: #dc2626; }

        /* 우측 메인 영역 */
        .main-content {
            flex: 1;
            margin-left: 240px;
            display: flex;
            flex-direction: column;
            min-width: 0;
        }
        .top-bar {
            height: 56px;
            background: #fff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0 30px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }
        .top-bar-title { font-size: 16px; font-weight: bold; color: #0f172a; }
        .top-bar-right { display: flex; align-items: center; gap: 12px; }
        .top-bar-user { font-size: 13px; color: #475569; }
        .btn-admin-main {
            padding: 6px 12px;
            background: #2563eb;
            color: #fff;
            text-decoration: none;
            border-radius: 6px;
            font-size: 12px;
            font-weight: bold;
        }
        .btn-admin-main:hover { background: #1d4ed8; }

        .container { padding: 30px; display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
        .card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 2px 6px rgba(0,0,0,0.08); }
        .card h3 { margin-top: 0; font-size: 16px; color: #1e293b; }
        .admin-nav-card {
            grid-column: 1 / -1;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            flex-wrap: wrap;
        }
        .admin-nav-card p { margin: 4px 0 0; font-size: 13px; color: #64748b; }
        .admin-nav-actions { display: flex; gap: 8px; flex-wrap: wrap; }
        .btn-card-link {
            display: inline-block;
            padding: 8px 14px;
            background: #0f172a;
            color: #fff;
            text-decoration: none;
            border-radius: 6px;
            font-size: 13px;
            font-weight: bold;
        }
        .btn-card-link:hover { background: #334155; }
        .btn-card-link.green { background: #059669; }
        .btn-card-link.green:hover { background: #047857; }
        .bar { fill: #3b82f6; transition: fill 0.2s; }
        .bar:hover { fill: #1d4ed8; }
    </style>
</head>
<body>
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="layout-wrapper">
    <!-- 좌측 메뉴 -->
    <aside class="left-sidebar">
        <div class="sidebar-brand">DSEDU ADMIN</div>
        <ul class="sidebar-menu">
            <c:choose>
                <c:when test="${not empty ALLOWED_MENUS}">
                    <c:forEach var="m" items="${ALLOWED_MENUS}">
                        <li>
                            <a href="<c:url value='${m.menuUrl}'/>" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
                        </li>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <li><a href="<c:url value='/admin/main'/>" class="${fn:contains(currentUri, '/admin/main') ? 'active' : ''}">관리자 메인</a></li>
                    <li><a href="<c:url value='/admin/instructors'/>" class="${fn:contains(currentUri, '/admin/instructors') ? 'active' : ''}">강사 관리 / 등록</a></li>
                </c:otherwise>
            </c:choose>
        </ul>
        <div class="sidebar-footer">
            <a href="<c:url value='/auth/logout'/>">로그아웃</a>
        </div>
    </aside>

    <!-- 우측 본문 -->
    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">관리자 대시보드</div>
            <div class="top-bar-right">
                <a href="<c:url value='/admin/main'/>" class="btn-admin-main">관리자 메인</a>
                <div class="top-bar-user">
                    <c:if test="${not empty sessionScope.LOGIN_USER}">
                        <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                    </c:if>
                </div>
            </div>
        </header>

        <div class="container">
            <div class="card admin-nav-card">
                <div>
                    <h3>관리자 메인 이동</h3>
                    <p>관리자 세션 확인·생성, 회원 계정 관리, 강사 등록 화면으로 이동합니다.</p>
                </div>
                <div class="admin-nav-actions">
                    <a href="<c:url value='/admin/main'/>" class="btn-card-link">관리자 메인으로 이동</a>
                    <a href="<c:url value='/admin/instructors'/>" class="btn-card-link green">강사 관리 / 등록</a>
                </div>
            </div>

            <div class="card">
                <h3>카테고리별 수료 인원 (D3 Bar Chart)</h3>
                <div id="barChart"></div>
            </div>
            <div class="card">
                <h3>월별 수료 추이 (D3 Line Chart)</h3>
                <div id="lineChart"></div>
            </div>
        </div>
    </div>
</div>

<script>
fetch('/admin/api/stats')
    .then(res => res.json())
    .then(data => {
        const catData = (data.categoryStats && data.categoryStats.length > 0) ? data.categoryStats : [
            {categoryNm: 'SW개발', compCnt: 42},
            {categoryNm: '정보보안', compCnt: 28},
            {categoryNm: '인공지능', compCnt: 35}
        ];
        const monData = (data.monthlyStats && data.monthlyStats.length > 0) ? data.monthlyStats : [
            {ym: '2026-07', cnt: 15}, {ym: '2026-08', cnt: 22},
            {ym: '2026-09', cnt: 30}, {ym: '2026-10', cnt: 27},
            {ym: '2026-11', cnt: 41}, {ym: '2026-12', cnt: 50}
        ];
        drawBarChart(catData);
        drawLineChart(monData);
    });

function drawBarChart(dataset) {
    const width = 480, height = 300, margin = {top: 20, right: 20, bottom: 40, left: 40};
    const svg = d3.select("#barChart").append("svg").attr("width", width).attr("height", height);
    const x = d3.scaleBand().domain(dataset.map(d => d.categoryNm)).range([margin.left, width - margin.right]).padding(0.35);
    const y = d3.scaleLinear().domain([0, (d3.max(dataset, d => d.compCnt) || 10) * 1.2]).range([height - margin.bottom, margin.top]);

    svg.append("g").attr("transform", `translate(0,\${height - margin.bottom})`).call(d3.axisBottom(x));
    svg.append("g").attr("transform", `translate(\${margin.left},0)`).call(d3.axisLeft(y));

    svg.selectAll(".bar").data(dataset).enter().append("rect")
        .attr("class", "bar")
        .attr("x", d => x(d.categoryNm))
        .attr("y", d => y(d.compCnt))
        .attr("width", x.bandwidth())
        .attr("height", d => height - margin.bottom - y(d.compCnt));
}

function drawLineChart(dataset) {
    const width = 480, height = 300, margin = {top: 20, right: 20, bottom: 40, left: 40};
    const svg = d3.select("#lineChart").append("svg").attr("width", width).attr("height", height);
    const x = d3.scalePoint().domain(dataset.map(d => d.ym)).range([margin.left, width - margin.right]);
    const y = d3.scaleLinear().domain([0, (d3.max(dataset, d => d.cnt) || 10) * 1.2]).range([height - margin.bottom, margin.top]);

    svg.append("g").attr("transform", `translate(0,\${height - margin.bottom})`).call(d3.axisBottom(x));
    svg.append("g").attr("transform", `translate(\${margin.left},0)`).call(d3.axisLeft(y));

    const line = d3.line().x(d => x(d.ym)).y(d => y(d.cnt));
    svg.append("path").datum(dataset).attr("fill", "none").attr("stroke", "#10b981").attr("stroke-width", 3).attr("d", line);

    svg.selectAll("circle").data(dataset).enter().append("circle")
        .attr("cx", d => x(d.ym)).attr("cy", d => y(d.cnt)).attr("r", 5).attr("fill", "#059669");
}
</script>
</body>
</html>