<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>접속로그이력 조회</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jqueryui/1.13.2/themes/base/jquery-ui.min.css"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/css/ui.jqgrid.min.css"/>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/jquery.jqgrid.min.js"></script>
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
        .wrap h2 { margin-top: 0; }
        .toolbar { margin-bottom: 12px; display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .toolbar label { font-size: 13px; font-weight: bold; color: #334155; }
        .toolbar input[type="date"],
        .toolbar input[type="text"],
        .toolbar select,
        .toolbar button {
            padding: 7px 12px;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            font-size: 13px;
            font-family: 'Malgun Gothic', sans-serif;
            background: #fff;
            color: #1e293b;
        }
        .toolbar button {
            background: #2563eb;
            color: #fff;
            border-color: #2563eb;
            font-weight: bold;
            cursor: pointer;
        }
        .toolbar button:hover { background: #1d4ed8; }
        .toolbar button.btn-reset {
            background: #64748b;
            border-color: #64748b;
        }
        .toolbar button.btn-reset:hover {
            background: #475569;
        }
    </style>
</head>
<body>
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="layout-wrapper">
    <!-- 좌측 메뉴 -->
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

    <!-- 우측 본문 -->
    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">접속로그이력 조회</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <h2>접속로그이력</h2>
            <div class="toolbar" id="searchToolbar">
                <label for="startDt">접속일:</label>
                <input type="date" id="startDt" name="startDt" />
                <span>~</span>
                <input type="date" id="endDt" name="endDt" />

                <label for="userId">사용자ID:</label>
                <input type="text" id="userId" name="userId" placeholder="사용자ID" style="width: 130px;" />

                <label for="ipAddr">접속IP:</label>
                <input type="text" id="ipAddr" name="ipAddr" placeholder="접속IP" style="width: 140px;" />

                <label for="reqUrl">요청URL:</label>
                <input type="text" id="reqUrl" name="reqUrl" placeholder="요청URL" style="width: 200px;" />

                <button type="button" id="btnSearch">조회</button>
                <button type="button" id="btnReset" class="btn-reset">초기화</button>
            </div>

            <table id="logHistGrid"></table>
            <div id="logHistPager"></div>
        </div>
    </div>
</div>

<script>
$(function() {
    const $grid = $("#logHistGrid");

    function getSearchParams() {
        return {
            startDt: ($("#startDt").val() || "").trim(),
            endDt: ($("#endDt").val() || "").trim(),
            userId: ($("#userId").val() || "").trim(),
            ipAddr: ($("#ipAddr").val() || "").trim(),
            reqUrl: ($("#reqUrl").val() || "").trim()
        };
    }

    $grid.jqGrid({
        url: '/admin/api/logHist/list',
        datatype: 'json',
        mtype: 'POST',
        ajaxGridOptions: { contentType: 'application/json; charset=UTF-8' },
        serializeGridData: function(postData) {
            const params = getSearchParams();
            params.page = postData.page || 1;
            params.rows = postData.rows || 20;
            return JSON.stringify(params);
        },
        colModel: [
            { label: '로그번호', name: 'logSeq', width: 85, align: 'center', key: true },
            { label: '사용자ID', name: 'userId', width: 120, align: 'center' },
            { label: '사용자명', name: 'userNm', width: 120, align: 'center' },
            { label: '접속IP', name: 'clientIp', width: 140, align: 'center' },
            { label: '요청URL', name: 'reqUri', width: 320, align: 'left' },
            { label: '메서드', name: 'httpMethod', width: 80, align: 'center' },
            { label: '접속일시', name: 'regDt', width: 165, align: 'center' }
        ],
        pager: '#logHistPager',
        rowNum: 20,
        rowList: [20, 50, 100],
        viewrecords: true,
        height: 400,
        autowidth: true,
        jsonReader: {
            root: 'rows',
            page: 'page',
            total: 'total',
            records: 'records',
            repeatitems: false,
            id: 'logSeq'
        },
        loadComplete: function(data) {
            if (typeof data === "string") {
                try {
                    data = JSON.parse(data);
                } catch (e) {
                    data = null;
                }
            }
            if (data && data.success === false) {
                alert(data.message || "접속로그이력 조회에 실패했습니다.");
            }
        },
        loadError: function(xhr) {
            alert("조회 중 오류가 발생했습니다. (HTTP " + xhr.status + ")");
        }
    });

    $("#btnSearch").click(function() {
        $grid.jqGrid("setGridParam", { page: 1, datatype: "json" }).trigger("reloadGrid");
    });

    $("#btnReset").click(function() {
        $("#startDt, #endDt, #userId, #ipAddr, #reqUrl").val("");
        $grid.jqGrid("setGridParam", { page: 1, datatype: "json" }).trigger("reloadGrid");
    });

    $("#searchToolbar input").keydown(function(e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            $grid.jqGrid("setGridParam", { page: 1, datatype: "json" }).trigger("reloadGrid");
        }
    });
});
</script>
</body>
</html>