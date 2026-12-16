<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>수강신청 - dsedu</title>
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
        .card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); margin-bottom: 20px; }
        .filter-bar { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; }
        .filter-bar select, .filter-bar input {
            padding: 8px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 13px;
            font-family: 'Malgun Gothic', sans-serif;
        }
        .btn-primary {
            padding: 8px 14px;
            background: #2563eb;
            color: #fff;
            border: none;
            border-radius: 6px;
            font-size: 13px;
            font-weight: bold;
            cursor: pointer;
            font-family: 'Malgun Gothic', sans-serif;
        }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-enroll {
            display: inline-block;
            padding: 6px 12px;
            background: #059669;
            color: #fff;
            border: none;
            border-radius: 5px;
            font-size: 12px;
            font-weight: bold;
            text-decoration: none;
            cursor: pointer;
        }
        .btn-enroll:hover { background: #047857; }
        table.data-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        table.data-table th, table.data-table td {
            padding: 11px 12px;
            border-bottom: 1px solid #e2e8f0;
            text-align: left;
        }
        table.data-table th { background: #f8fafc; color: #334155; font-weight: bold; }
        .badge { display: inline-block; padding: 3px 8px; border-radius: 999px; font-size: 11px; font-weight: bold; background: #eff6ff; color: #2563eb; }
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
            <div class="top-bar-title">수강신청</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <div class="filter-bar">
                    <select id="categoryCd">
                        <option value="">전체 분야</option>
                        <option value="SW">SW개발</option>
                        <option value="SEC">정보보안</option>
                        <option value="AI">인공지능</option>
                    </select>
                    <input type="text" id="searchKeyword" placeholder="과정명 검색" style="width:240px;" />
                    <button type="button" class="btn-primary" id="btnSearch">조회</button>
                </div>
            </div>

            <div class="card">
                <h3 style="margin-top:0; font-size:15px;">개설 교육 과정 목록</h3>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>과정코드</th>
                            <th>분야</th>
                            <th>과정명</th>
                            <th>교육기간</th>
                            <th>수강인원</th>
                            <th style="text-align:center;">신청</th>
                        </tr>
                    </thead>
                    <tbody id="courseTbody">
                        <c:choose>
                            <c:when test="${not empty courseList}">
                                <c:forEach var="cItem" items="${courseList}">
                                    <tr>
                                        <td>${cItem.courseId}</td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${not empty cItem.categoryNm}">${cItem.categoryNm}</c:when>
                                                <c:otherwise>${cItem.categoryCd}</c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>${cItem.courseNm}</td>
                                        <td>${cItem.eduPeriod}</td>
                                        <td>${cItem.enrollCnt} / ${cItem.capacity}</td>
                                        <td style="text-align:center;">
                                            <a href="<c:url value='/user/courseEnroll'><c:param name='courseId' value='${cItem.courseId}'/></c:url>"
                                               class="btn-enroll">
                                                수강신청
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="6" style="text-align:center; color:#64748b; padding:24px;">조회된 교육 과정이 없습니다.</td>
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
$(function() {
    $("#btnSearch").click(function() {
        const params = {
            categoryCd: $("#categoryCd").val(),
            keyword: $("#searchKeyword").val().trim()
        };
        $.get("/user/api/courses", params, function(list) {
            const $tbody = $("#courseTbody").empty();
            if (!list || list.length === 0) {
                $tbody.append('<tr><td colspan="6" style="text-align:center; color:#64748b; padding:24px;">조회된 교육 과정이 없습니다.</td></tr>');
                return;
            }
            list.forEach(function(item) {
                const row = '<tr>'
                    + '<td>' + item.courseId + '</td>'
                    + '<td><span class="badge">' + (item.categoryNm || '') + '</span></td>'
                    + '<td><strong>' + item.courseNm + '</strong></td>'
                    + '<td>' + (item.eduPeriod || '') + '</td>'
                    + '<td>' + (item.enrollCnt || 0) + ' / ' + (item.capacity || 0) + '</td>'
                    + '<td style="text-align:center;"><a href="/user/courseEnroll?courseId=' + encodeURIComponent(item.courseId) + '" class="btn-enroll">수강신청</a></td>'
                    + '</tr>';
                $tbody.append(row);
            });
        });
    });

    $("#searchKeyword").keypress(function(e) {
        if (e.which === 13) $("#btnSearch").click();
    });
});
</script>
</body>
</html>