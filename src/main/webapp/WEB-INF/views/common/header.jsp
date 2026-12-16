<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>DSEDU 교육관리시스템</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            font-family: 'Malgun Gothic', sans-serif;
            background: #f1f5f9;
            color: #1e293b;
        }
        .layout-wrapper {
            display: flex;
            min-height: 100vh;
        }
        /* 좌측 사이드바 영역 */
        .left-sidebar {
            width: 240px;
            background: #0f172a;
            color: #e2e8f0;
            display: flex;
            flex-direction: column;
            flex-shrink: 0;
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            z-index: 100;
            transition: width 0.2s;
        }
        .sidebar-brand {
            height: 60px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 20px;
            font-size: 18px;
            font-weight: bold;
            color: #ffffff;
            background: #020617;
            border-bottom: 1px solid #1e293b;
            letter-spacing: 0.5px;
        }
        .sidebar-brand a {
            color: #ffffff;
            text-decoration: none;
        }
        .sidebar-section-title {
            padding: 18px 20px 8px;
            font-size: 11px;
            font-weight: bold;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.8px;
        }
        .left-menu {
            list-style: none;
            margin: 0;
            padding: 0 10px;
            flex: 1;
            overflow-y: auto;
        }
        .left-menu li {
            margin-bottom: 4px;
        }
        .left-menu a {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 11px 14px;
            border-radius: 6px;
            color: #cbd5e1;
            text-decoration: none;
            font-size: 14px;
            transition: background 0.15s, color 0.15s;
        }
        .left-menu a:hover {
            background: #1e293b;
            color: #ffffff;
        }
        .left-menu a.active {
            background: #2563eb;
            color: #ffffff;
            font-weight: bold;
        }
        .sidebar-footer {
            padding: 14px 18px;
            border-top: 1px solid #1e293b;
            font-size: 12px;
            color: #94a3b8;
        }

        /* 우측 메인 영역 */
        .main-area {
            flex: 1;
            margin-left: 240px;
            display: flex;
            flex-direction: column;
            min-width: 0;
        }
        .top-utility-bar {
            height: 60px;
            background: #ffffff;
            border-bottom: 1px solid #e2e8f0;
            padding: 0 28px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .page-breadcrumb {
            font-size: 15px;
            font-weight: bold;
            color: #1e293b;
        }
        .user-actions {
            display: flex;
            align-items: center;
            gap: 14px;
            font-size: 13px;
            color: #475569;
        }
        .role-badge {
            background: #eff6ff;
            color: #2563eb;
            font-weight: bold;
            padding: 3px 8px;
            border-radius: 999px;
            font-size: 11px;
        }
        .btn-logout {
            padding: 6px 12px;
            background: #ef4444;
            color: #ffffff;
            border-radius: 5px;
            text-decoration: none;
            font-size: 12px;
            font-weight: bold;
        }
        .btn-logout:hover {
            background: #dc2626;
        }
        .content-body {
            flex: 1;
            padding: 24px 28px;
        }
    </style>
</head>
<body>
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="layout-wrapper">
    <!-- 좌측 고정 메뉴 -->
    <aside class="left-sidebar">
        <div class="sidebar-brand">
            <a href="${sessionScope.LOGIN_USER.roleCd eq 'ADMIN' ? '/admin/dashboard' : '/user/main'}">
                DSEDU LMS
            </a>
        </div>

        <c:choose>
            <%-- 관리자 메뉴 --%>
            <c:when test="${sessionScope.LOGIN_USER.roleCd eq 'ADMIN'}">
                <div class="sidebar-section-title">관리자 메뉴</div>
                <ul class="left-menu">
                    <li>
                        <a href="/admin/dashboard" class="${fn:contains(currentUri, 'dashboard') ? 'active' : ''}">
                            대시보드
                        </a>
                    </li>
                    <li>
                        <a href="/admin/menuMng" class="${fn:contains(currentUri, 'menuMng') ? 'active' : ''}">
                            메뉴 관리
                        </a>
                    </li>
                    <li>
                        <a href="/admin/codeMng" class="${fn:contains(currentUri, 'codeMng') ? 'active' : ''}">
                            공통코드 관리
                        </a>
                    </li>
                    <li>
                        <a href="/admin/userMng" class="${fn:contains(currentUri, 'userMng') ? 'active' : ''}">
                            관리자/회원 관리
                        </a>
                    </li>
                </ul>
            </c:when>

            <%-- 일반 학습자 메뉴 --%>
            <c:otherwise>
                <div class="sidebar-section-title">학습자 메뉴</div>
                <ul class="left-menu">
                    <li>
                        <a href="/user/main" class="${fn:contains(currentUri, 'main') ? 'active' : ''}">
                            나의 강의실
                        </a>
                    </li>
                    <li>
                        <a href="/user/courseList" class="${fn:contains(currentUri, 'courseList') ? 'active' : ''}">
                            수강신청
                        </a>
                    </li>
                    <li>
                        <a href="/user/myHistory" class="${fn:contains(currentUri, 'myHistory') ? 'active' : ''}">
                            수강이력 / 수료증
                        </a>
                    </li>
                </ul>
            </c:otherwise>
        </c:choose>

        <div class="sidebar-footer">
            &copy; DSEDU System
        </div>
    </aside>

    <!-- 우측 상단 바 + 본문 영역 시작 -->
    <div class="main-area">
        <header class="top-utility-bar">
            <div class="page-breadcrumb">교육관리 포털</div>
            <div class="user-actions">
                <span class="role-badge">${sessionScope.LOGIN_USER.roleCd}</span>
                <span><strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})님</span>
                <a href="/auth/logout" class="btn-logout">로그아웃</a>
            </div>
        </header>

        <main class="content-body">