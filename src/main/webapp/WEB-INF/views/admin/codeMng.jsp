<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>공통코드 관리 - dsedu</title>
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

        .wrap { padding: 24px; display: grid; grid-template-columns: 1fr 1.6fr; gap: 20px; }
        .panel { background: #fff; padding: 16px; border-radius: 8px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); min-width: 0; }
        .toolbar { margin-bottom: 10px; display: flex; justify-content: space-between; align-items: center; gap: 8px; flex-wrap: wrap; }
        .toolbar button {
            padding: 6px 12px;
            border-radius: 6px;
            border: 1px solid #2563eb;
            background: #2563eb;
            color: #fff;
            font-size: 12px;
            font-weight: bold;
            cursor: pointer;
            font-family: 'Malgun Gothic', sans-serif;
        }
        .toolbar button:hover { background: #1d4ed8; }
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
            <div class="top-bar-title">공통코드 관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="panel">
                <div class="toolbar">
                    <h3 style="margin:0;">코드 그룹 (마스터)</h3>
                </div>
                <table id="grpGrid"></table>
                <div id="grpPager"></div>
            </div>

            <div class="panel">
                <div class="toolbar">
                    <h3 style="margin:0;">상세 코드 <span id="selectedGrpLabel" style="color:#2563eb;"></span></h3>
                    <div>
                        <button type="button" id="btnAddDtl">상세코드 추가</button>
                        <button type="button" id="btnSaveDtl">상세코드 저장</button>
                    </div>
                </div>
                <table id="dtlGrid"></table>
                <div id="dtlPager"></div>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    let currentGrpCd = "";

    $("#grpGrid").jqGrid({
        url: '/admin/api/code/groups',
        datatype: 'json',
        mtype: 'GET',
        colModel: [
            { label: '그룹코드', name: 'grpCd', width: 110, key: true },
            { label: '그룹명', name: 'grpNm', width: 160 },
            { label: '사용', name: 'useYn', width: 60, align: 'center' }
        ],
        pager: '#grpPager',
        rowNum: 15,
        height: 360,
        autowidth: true,
        onSelectRow: function(grpCd) {
            currentGrpCd = grpCd;
            $("#selectedGrpLabel").text("[" + grpCd + "]");
            $("#dtlGrid").jqGrid('setGridParam', {
                url: '/admin/api/code/details',
                postData: { grpCd: currentGrpCd },
                datatype: 'json'
            }).trigger("reloadGrid");
        },
        loadComplete: function(data) {
            if (data && data.length > 0 && !currentGrpCd) {
                $("#grpGrid").jqGrid('setSelection', data[0].grpCd, true);
            }
        }
    });

    $("#dtlGrid").jqGrid({
        datatype: 'local',
        colModel: [
            { label: '그룹코드', name: 'grpCd', width: 90, editable: false },
            { label: '상세코드', name: 'dtlCd', width: 100, editable: true, key: true },
            { label: '상세코드명', name: 'dtlNm', width: 180, editable: true },
            { label: '정렬순서', name: 'sortOrdr', width: 70, align: 'center', editable: true },
            { label: '사용여부', name: 'useYn', width: 70, align: 'center', editable: true, edittype: 'select', editoptions: { value: 'Y:Y;N:N' } }
        ],
        pager: '#dtlPager',
        rowNum: 15,
        height: 360,
        autowidth: true,
        onSelectRow: function(id) {
            $("#dtlGrid").jqGrid('editRow', id, true);
        }
    });

    $("#btnAddDtl").click(function() {
        if (!currentGrpCd) return alert("먼저 좌측에서 코드 그룹을 선택하세요.");
        const newCode = "NEW_" + Math.floor(10 + Math.random() * 89);
        $("#dtlGrid").jqGrid('addRowData', newCode, {
            grpCd: currentGrpCd, dtlCd: newCode, dtlNm: '', sortOrdr: 1, useYn: 'Y'
        });
        $("#dtlGrid").jqGrid('editRow', newCode, true);
    });

    $("#btnSaveDtl").click(function() {
        const selId = $("#dtlGrid").jqGrid('getGridParam', 'selrow');
        if (!selId) return alert("저장할 상세코드 행을 선택하세요.");
        $("#dtlGrid").jqGrid('saveRow', selId, { url: 'clientArray' });
        const rowData = $("#dtlGrid").jqGrid('getRowData', selId);
        rowData.grpCd = currentGrpCd;

        $.ajax({
            url: '/admin/api/code/details/save',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(rowData),
            success: function() {
                alert("공통코드가 저장되었습니다.");
                $("#dtlGrid").trigger("reloadGrid");
            }
        });
    });
});
</script>
</body>
</html>