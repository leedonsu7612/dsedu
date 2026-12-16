<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<aside class="left-sidebar">
    <div class="sidebar-brand">DSEDU ADMIN</div>
    <ul class="sidebar-menu">
        <c:forEach var="m" items="${ALLOWED_MENUS}">
            <li>
                <a href="${m.menuUrl}" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
            </li>
        </c:forEach>
    </ul>
    <div class="sidebar-footer">
        <a href="/auth/logout">로그아웃</a>
    </div>
</aside>

<div class="main-content">
    <header class="top-bar">
        <div class="top-bar-title"><c:out value="${param.pageTitle}" default="관리자 페이지" /></div>
        <div class="top-bar-user">
            <c:if test="${not empty sessionScope.LOGIN_USER}">
                <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
            </c:if>
        </div>
    </header>