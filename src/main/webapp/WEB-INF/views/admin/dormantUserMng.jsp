<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>휴면계정관리 - DSEDU ADMIN</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jqueryui/1.13.2/themes/base/jquery-ui.min.css" />
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/css/ui.jqgrid.min.css" />
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://code.jquery.com/ui/1.13.2/jquery-ui.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/jquery.jqgrid.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }
        .layout-wrapper { display: flex; min-height: 100vh; }

        .left-sidebar {
            width: 240px; background: #1e293b; color: #fff;
            position: fixed; top: 0; left: 0; bottom: 0;
            display: flex; flex-direction: column; z-index: 100;
        }
        .sidebar-brand {
            padding: 18px 20px; font-size: 17px; font-weight: bold;
            background: #0f172a; border-bottom: 1px solid #334155;
        }
        .sidebar-menu { list-style: none; margin: 0; padding: 12px 10px; flex: 1; overflow-y: auto; }
        .sidebar-menu li { margin-bottom: 4px; }
        .sidebar-menu a {
            display: block; padding: 11px 14px; color: #cbd5e1; text-decoration: none;
            font-weight: bold; font-size: 14px; border-radius: 6px;
        }
        .sidebar-menu a:hover { background: #334155; color: #fff; }
        .sidebar-menu a.active { background: #2563eb; color: #fff; }
        .sidebar-footer { padding: 14px 16px; border-top: 1px solid #334155; }
        .sidebar-footer a {
            display: block; text-align: center; padding: 8px 12px;
            background: #ef4444; color: #fff; text-decoration: none;
            border-radius: 6px; font-size: 13px; font-weight: bold;
        }

        .main-content { flex: 1; margin-left: 240px; display: flex; flex-direction: column; min-width: 0; }
        .top-bar {
            height: 56px; background: #fff; border-bottom: 1px solid #e2e8f0;
            padding: 0 24px; display: flex; align-items: center; justify-content: space-between;
        }
        .top-bar-title { font-size: 16px; font-weight: bold; color: #0f172a; }
        .top-bar-user { font-size: 13px; color: #475569; }

        .wrap { padding: 24px; }
        .page-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; flex-wrap: wrap; gap: 10px; }
        .page-head h2 { margin: 0; font-size: 20px; }

        .toolbar {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 8px;
            padding: 14px 16px; margin-bottom: 14px;
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
        }
        .toolbar label { font-size: 13px; font-weight: bold; color: #334155; }
        .toolbar input, .toolbar select {
            height: 34px; padding: 0 10px; border: 1px solid #cbd5e1;
            border-radius: 6px; font-size: 13px; background: #fff; color: #1e293b;
        }
        .btn {
            height: 34px; padding: 0 14px; border: 1px solid transparent;
            border-radius: 6px; font-size: 13px; font-weight: bold; cursor: pointer;
        }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-warning { background: #d97706; color: #fff; }
        .btn-warning:hover { background: #b45309; }
        .btn-success { background: #059669; color: #fff; }
        .btn-success:hover { background: #047857; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }

        .grid-panel { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 14px 16px; }
        .guide-note { margin-top: 10px; font-size: 12px; color: #64748b; }
    </style>
</head>
<body>
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="layout-wrapper">
    <aside class="left-sidebar">
        <div class="sidebar-brand">DSEDU ADMIN</div>
        <ul class="sidebar-menu">
            <c:forEach var="m" items="${ALLOWED_MENUS}">
                <li>
                    <a href="${pageContext.request.contextPath}${m.menuUrl}"
                       class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
                </li>
            </c:forEach>
        </ul>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">휴면계정관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="page-head">
                <h2>휴면계정 목록</h2>
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <button type="button" id="btnSetDormant" class="btn btn-warning">선택 휴면전환</button>
                    <button type="button" id="btnRestoreDormant" class="btn btn-success">선택 휴면해제</button>
                </div>
            </div>

            <div class="toolbar" id="dormantSearchToolbar">
                <label for="srchAccountStat">계정상태:</label>
                <select id="srchAccountStat">
                    <option value="">전체</option>
                    <option value="DORMANT" selected>휴면 (DORMANT)</option>
                    <option value="ACTIVE">정상 (ACTIVE)</option>
                </select>

                <label for="srchInactiveDays">미접속 기준(일):</label>
                <input type="number" id="srchInactiveDays" value="365" min="1" max="3650" style="width: 85px;" />

                <label for="srchUserId">사용자ID:</label>
                <input type="text" id="srchUserId" placeholder="사용자ID" style="width: 140px;" />

                <label for="srchUserNm">성명:</label>
                <input type="text" id="srchUserNm" placeholder="성명" style="width: 140px;" />

                <button type="button" id="btnSearch" class="btn btn-primary">조회</button>
                <button type="button" id="btnReset" class="btn btn-secondary">초기화</button>
            </div>

            <div class="grid-panel">
                <table id="dormantGrid"></table>
                <div id="dormantPager"></div>
                <div class="guide-note">
                    * 체크박스로 여러 계정을 선택한 뒤 <strong>선택 휴면전환</strong> 또는 <strong>선택 휴면해제</strong>를 실행할 수 있습니다.
                </div>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const $grid =$('#dormantGrid');

    function getSearchParams() {
        return {
            accountStat: $('#srchAccountStat').val() || '',
            inactiveDays: parseInt($('#srchInactiveDays').val(), 10) || 365,
            userId: ($('#srchUserId').val() || '').trim(),
            userNm: ($('#srchUserNm').val() || '').trim()
        };
    }

    $grid.jqGrid({
        url: ctx + '/admin/api/dormant-users/list',
        datatype: 'json',
        mtype: 'POST',
        ajaxGridOptions: { contentType: 'application/json; charset=UTF-8' },
        serializeGridData: function(postData) {
            const p = getSearchParams();
            p.page = postData.page || 1;
            p.rows = postData.rows || 20;
            return JSON.stringify(p);
        },
        colModel: [
            { label: '사용자ID', name: 'userId', width: 130, align: 'center', key: true },
            { label: '성명', name: 'userNm', width: 130, align: 'center' },
            { label: '권한코드', name: 'roleCd', width: 100, align: 'center' },
            { label: '계정상태', name: 'accountStat', width: 105, align: 'center' },
            { label: '미접속일수', name: 'inactiveDays', width: 100, align: 'right' },
            { label: '마지막접속일시', name: 'lastLoginDt', width: 165, align: 'center' },
            { label: '휴면전환일시', name: 'dormantDt', width: 165, align: 'center' },
            { label: '사용여부', name: 'useYn', width: 85, align: 'center' }
        ],
        pager: '#dormantPager',
        rowNum: 20,
        rowList: [20, 50, 100],
        multiselect: true,
        viewrecords: true,
        height: 400,
        autowidth: true,
        jsonReader: {
            root: 'rows',
            page: 'page',
            total: 'total',
            records: 'records',
            repeatitems: false,
            id: 'userId'
        },
        loadError: function(xhr) {
            alert('휴면계정 목록 조회 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
        }
    });

    function getSelectedUserIds() {
        const ids = $grid.jqGrid('getGridParam', 'selarrrow') || [];
        return Array.isArray(ids) ? ids.map(String) : [];
    }

    function changeDormantStatus(targetStat, confirmMsg) {
        const userIds = getSelectedUserIds();
        if (!userIds.length) {
            alert('대상 계정을 하나 이상 선택하세요.');
            return;
        }
        if (!confirm(confirmMsg)) {
            return;
        }

        $.ajax({
            url: ctx + '/admin/api/dormant-users/status',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({
                userIds: userIds,
                accountStat: targetStat
            }),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '처리되었습니다.');
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '처리에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('상태 변경 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    }

    $('#btnSearch').click(function() {
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#btnReset').click(function() {
        $('#srchAccountStat').val('DORMANT');
        $('#srchInactiveDays').val('365');
        $('#srchUserId, #srchUserNm').val('');
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#dormantSearchToolbar input').keydown(function(e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
        }
    });

    $('#btnSetDormant').click(function() {
        changeDormantStatus('DORMANT', '선택한 계정을 휴면(DORMANT) 상태로 전환하시겠습니까?');
    });

    $('#btnRestoreDormant').click(function() {
        changeDormantStatus('ACTIVE', '선택한 계정의 휴면을 해제하고 정상(ACTIVE) 상태로 복구하시겠습니까?');
    });
});
</script>
</body>
</html>