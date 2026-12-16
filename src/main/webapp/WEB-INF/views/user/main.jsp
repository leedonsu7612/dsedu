<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>나의 강의실 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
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
            padding: 0 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .top-bar-title { font-size: 16px; font-weight: bold; color: #0f172a; }
        .top-bar-user { font-size: 13px; color: #475569; }

        .wrap { padding: 24px; }
        .summary-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 24px; }
        .card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); }
        .card h3 { margin: 0 0 8px; font-size: 14px; color: #64748b; }
        .card .stat-num { font-size: 26px; font-weight: bold; color: #0f172a; }

        .section-head {
            display: flex; align-items: center; justify-content: space-between;
            gap: 12px; margin-bottom: 14px; flex-wrap: wrap;
        }
        .section-title { margin: 0; font-size: 16px; font-weight: bold; color: #0f172a; }
        .btn-refresh {
            height: 32px; padding: 0 12px; border: 1px solid #cbd5e1; border-radius: 6px;
            background: #fff; color: #1e293b; font-size: 12px; font-weight: bold; cursor: pointer;
        }
        .btn-refresh:hover { background: #f8fafc; }

        .progress-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .progress-table th, .progress-table td {
            padding: 11px 12px; border-bottom: 1px solid #e2e8f0; text-align: left; vertical-align: middle;
        }
        .progress-table th { background: #f8fafc; color: #475569; font-weight: bold; }
        .mini-track {
            width: 120px; height: 8px; background: #e2e8f0; border-radius: 999px;
            overflow: hidden; display: inline-block; vertical-align: middle; margin-right: 8px;
        }
        .mini-fill { height: 100%; background: #2563eb; width: 0%; }
        .badge-done {
            background: #dcfce7; color: #166534; padding: 2px 8px;
            border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .badge-ing {
            background: #fef3c7; color: #92400e; padding: 2px 8px;
            border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .btn-watch {
            display: inline-block; padding: 5px 10px; background: #2563eb; color: #fff;
            text-decoration: none; border-radius: 5px; font-size: 12px; font-weight: bold;
        }
        .btn-watch:hover { background: #1d4ed8; }
        .empty-row { text-align: center; color: #64748b; padding: 28px 12px; }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="layout-wrapper">
    <!-- 좌측 메뉴 -->
    <aside class="left-sidebar">
        <div class="sidebar-brand">DSEDU USER</div>
        <ul class="sidebar-menu">
            <c:choose>
                <c:when test="${not empty ALLOWED_MENUS}">
                    <c:forEach var="m" items="${ALLOWED_MENUS}">
                        <li>
                            <a href="${ctx}${m.menuUrl}" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
                        </li>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <li><a href="${ctx}/user/main" class="${fn:contains(currentUri, 'main') ? 'active' : ''}">나의 강의실</a></li>
                    <li><a href="${ctx}/user/videos" class="${fn:contains(currentUri, 'videos') ? 'active' : ''}">동영상 시청</a></li>
                    <li><a href="${ctx}/user/courseList" class="${fn:contains(currentUri, 'courseList') ? 'active' : ''}">수강신청</a></li>
                    <li><a href="${ctx}/user/myHistory" class="${fn:contains(currentUri, 'myHistory') ? 'active' : ''}">수강이력 / 수료증</a></li>
                </c:otherwise>
            </c:choose>
        </ul>
        <div class="sidebar-footer">
            <a href="${ctx}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <!-- 우측 본문 -->
    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">나의 강의실</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="summary-grid">
                <div class="card">
                    <h3>진도율 확인</h3>
                    <div class="stat-num" id="avgProgressRate">${empty avgProgressRate ? 0 : avgProgressRate}%</div>
                </div>
                <div class="card">
                    <h3>수강 중인 과정</h3>
                    <div class="stat-num" id="inProgressCount">${empty inProgressCount ? 0 : inProgressCount}건</div>
                </div>
                <div class="card">
                    <h3>수료 완료 과정</h3>
                    <div class="stat-num" id="completedCount">${empty completedCount ? 0 : completedCount}건</div>
                </div>
                <div class="card">
                    <h3>발급 가능 수료증</h3>
                    <div class="stat-num" id="certificateCount">${empty certificateCount ? 0 : certificateCount}장</div>
                </div>
            </div>

            <div class="card" style="margin-bottom:20px;">
                <div class="section-head">
                    <h3 class="section-title">진도율 확인</h3>
                    <button type="button" id="btnRefreshProgress" class="btn-refresh">진도율 새로고침</button>
                </div>
                <div style="overflow-x:auto;">
                    <table class="progress-table">
                        <thead>
                            <tr>
                                <th>동영상명</th>
                                <th>최근 시청 위치</th>
                                <th>진도율</th>
                                <th>이수 상태</th>
                                <th>시청</th>
                            </tr>
                        </thead>
                        <tbody id="progressListBody">
                            <c:choose>
                                <c:when test="${not empty videoProgressList}">
                                    <c:forEach var="item" items="${videoProgressList}">
                                        <c:set var="rate" value="${empty item.progressRate ? 0 : item.progressRate}" />
                                        <c:set var="posSec" value="${empty item.lastPosSec ? 0 : item.lastPosSec}" />
                                        <c:set var="doneYn" value="${item.completedYn eq 'Y'}" />
                                        <tr>
                                            <td><strong><c:out value="${item.vidTitle}" /></strong></td>
                                            <td>${posSec}초</td>
                                            <td>
                                                <div class="mini-track"><div class="mini-fill" style="width:${rate}%;"></div></div>
                                                <strong>${rate}%</strong>
                                            </td>
                                            <td>
                                                <span class="${doneYn ? 'badge-done' : 'badge-ing'}">${doneYn ? '이수 완료' : '수강 중'}</span>
                                            </td>
                                            <td>
                                                <a class="btn-watch" href="${ctx}/user/videos/${item.vidSeq}">이어보기</a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:when>
                                <c:otherwise>
                                    <tr>
                                        <td colspan="5" class="empty-row">
                                            표시할 진도 이력이 없습니다. <a href="${ctx}/user/videos">동영상 시청</a>에서 강의를 시작해 보세요.
                                        </td>
                                    </tr>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>

            <div class="card">
                <h3 style="font-size:16px; color:#1e293b; margin-bottom:12px;">학습 안내</h3>
                <p style="margin:0; color:#475569; font-size:14px; line-height:1.6;">
                    좌측 메뉴에서 수강신청, 진도율 확인, 수료증 조회 기능을 이용할 수 있습니다.
                </p>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${ctx}';

    function renderProgressRows(rows) {
        const $tbody =$('#progressListBody');
        if (!Array.isArray(rows) || rows.length === 0) {
            $tbody.html('<tr><td colspan="5" class="empty-row">표시할 진도 이력이 없습니다. <a href="' + ctx + '/user/videos">동영상 시청</a>에서 강의를 시작해 보세요.</td></tr>');
            $('#avgProgressRate').text('0%');
            return;
        }

        let sumRate = 0;
        let doneCnt = 0;
        let ingCnt =