<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>수강이력 / 수료증 - dsedu</title>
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
        .card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); }
        table.data-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        table.data-table th, table.data-table td {
            padding: 11px 12px;
            border-bottom: 1px solid #e2e8f0;
            text-align: left;
        }
        table.data-table th { background: #f8fafc; color: #334155; font-weight: bold; }
        .progress-wrap { width: 120px; height: 8px; background: #e2e8f0; border-radius: 999px; overflow: hidden; display: inline-block; vertical-align: middle; margin-right: 6px; }
        .progress-bar { height: 100%; background: #2563eb; }
        .status-done { color: #059669; font-weight: bold; }
        .status-ing { color: #d97706; font-weight: bold; }
        .btn-cert {
            padding: 6px 10px;
            background: #1e293b;
            color: #fff;
            border: none;
            border-radius: 5px;
            font-size: 12px;
            font-weight: bold;
            cursor: pointer;
        }
        .btn-cert:hover { background: #0f172a; }
        .btn-cert:disabled { background: #cbd5e1; cursor: not-allowed; }
    </style>
</head>
<body>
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
                            <a href="${m.menuUrl}" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
                        </li>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <li><a href="/user/main" class="${fn:contains(currentUri, 'main') ? 'active' : ''}">나의 강의실</a></li>
                    <li><a href="/user/courseList" class="${fn:contains(currentUri, 'courseList') ? 'active' : ''}">수강신청</a></li>
                    <li><a href="/user/myHistory" class="${fn:contains(currentUri, 'myHistory') ? 'active' : ''}">수강이력 / 수료증</a></li>
                </c:otherwise>
            </c:choose>
        </ul>
        <div class="sidebar-footer">
            <a href="/auth/logout">로그아웃</a>
        </div>
    </aside>

    <!-- 우측 본문 -->
    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">수강이력 / 수료증</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <h3 style="margin-top:0; font-size:15px;">나의 수강 및 수료 내역</h3>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>과정명</th>
                            <th>신청일</th>
                            <th>진도율</th>
                            <th>수료상태</th>
                            <th style="text-align:center;">수료증</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty historyList}">
                                <c:forEach var="h" items="${historyList}">
                                    <tr>
                                        <td><strong>${h.courseNm}</strong></td>
                                        <td>${h.applyDt}</td>
                                        <td>
                                            <div class="progress-wrap">
                                                <div class="progress-bar" style="width:${h.progressRate}%;"></div>
                                            </div>
                                            <span>${h.progressRate}%</span>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${h.completeYn eq 'Y'}">
                                                    <span class="status-done">수료완료</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="status-ing">수강중</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td style="text-align:center;">
                                            <button type="button"
                                                    class="btn-cert"
                                                    <c:if test="${h.completeYn ne 'Y'}">disabled</c:if>
                                                    onclick="openCertificate('${h.enrollId}')">
                                                수료증 출력
                                            </button>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="5" style="text-align:center; color:#64748b; padding:24px;">수강 이력이 없습니다.</td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
function openCertificate(enrollId) {
    window.open("/user/certificate/" + enrollId, "certificatePopup", "width=820,height=640,scrollbars=yes");
}
</script>
</body>
</html>