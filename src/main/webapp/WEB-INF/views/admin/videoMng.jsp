<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>동영상관리 - DSEDU ADMIN</title>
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
        .btn-success { background: #059669; color: #fff; }
        .btn-success:hover { background: #047857; }
        .btn-danger { background: #dc2626; color: #fff; }
        .btn-danger:hover { background: #b91c1c; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }

        .grid-panel { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 14px 16px; }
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
            <div class="top-bar-title">동영상관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="page-head">
                <h2>동영상 목록</h2>
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <button type="button" id="btnOpenCreate" class="btn btn-success">동영상 등록</button>
                    <button type="button" id="btnOpenEdit" class="btn btn-primary">선택 수정</button>
                    <button type="button" id="btnDeleteVideo" class="btn btn-danger">선택 삭제</button>
                </div>
            </div>

            <div class="toolbar" id="videoSearchToolbar">
                <label for="srchVidType">동영상구분:</label>
                <select id="srchVidType">
                    <option value="">전체</option>
                    <option value="LECTURE">강의영상</option>
                    <option value="ORIENTATION">오리엔테이션</option>
                    <option value="PROMO">홍보/안내</option>
                    <option value="ETC">기타</option>
                </select>

                <label for="srchKeyword">검색어:</label>
                <input type="text" id="srchKeyword" placeholder="코드/제목/설명" style="width: 200px;" />

                <label for="srchUseYn">사용여부:</label>
                <select id="srchUseYn">
                    <option value="">전체</option>
                    <option value="Y">사용 (Y)</option>
                    <option value="N">미사용 (N)</option>
                </select>

                <button type="button" id="btnSearch" class="btn btn-primary">조회</button>
                <button type="button" id="btnReset" class="btn btn-secondary">초기화</button>
            </div>

            <div class="grid-panel">
                <table id="videoGrid"></table>
                <div id="videoPager"></div>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const $grid = $('#videoGrid');

    function formatVidType(cellVal) {
        const map = {
            LECTURE: '강의영상',
            ORIENTATION: '오리엔테이션',
            PROMO: '홍보/안내',
            ETC: '기타'
        };
        return map[cellVal] || cellVal || '';
    }

    function formatDuration(sec) {
        const totalSec = Number(sec || 0);
        if (!totalSec || totalSec < 0) return '00:00';
        const mins = Math.floor(totalSec / 60);
        const remSec = totalSec % 60;
        return String(mins).padStart(2, '0') + ':' + String(remSec).padStart(2, '0');
    }

    function getSearchParams() {
        return {
            vidType: $('#srchVidType').val() || '',
            keyword: ($('#srchKeyword').val() || '').trim(),
            useYn: $('#srchUseYn').val() || ''
        };
    }

    $grid.jqGrid({
        url: ctx + '/admin/api/videos/list',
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
            { label: '번호', name: 'vidSeq', width: 70, align: 'center', key: true },
            { label: '동영상코드', name: 'vidCd', width: 130, align: 'center' },
            { label: '구분코드', name: 'vidType', hidden: true },
            {
                label: '동영상구분', name: 'vidTypeNm', width: 110, align: 'center',
                formatter: function(val, opts, row) {
                    return formatVidType(row.vidType);
                }
            },
            { label: '제목', name: 'vidTitle', width: 240, align: 'left' },
            { label: '영상 URL', name: 'videoUrl', width: 280, align: 'left' },
            {
                label: '재생시간', name: 'durationText', width: 90, align: 'center',
                formatter: function(val, opts, row) {
                    return formatDuration(row.durationSec);
                }
            },
            { label: '정렬순서', name: 'sortOrd', width: 80, align: 'right' },
            { label: '사용여부', name: 'useYn', width: 80, align: 'center' },
            { label: '등록일시', name: 'regDt', width: 150, align: 'center' }
        ],
        pager: '#videoPager',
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
            id: 'vidSeq'
        },
        ondblClickRow: function(rowId) {
            if (!rowId) return;
            const rowData = $grid.jqGrid('getRowData', rowId);
            const seq = rowData.vidSeq || rowId;
            location.href = ctx + '/admin/videoForm?vidSeq=' + encodeURIComponent(seq);
        },
        loadError: function(xhr) {
            alert('동영상 목록 조회 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
        }
    });

    $('#btnSearch').click(function() {
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#btnReset').click(function() {
        $('#srchVidType, #srchKeyword, #srchUseYn').val('');
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#videoSearchToolbar input').keydown(function(e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
        }
    });

    $('#btnOpenCreate').click(function() {
        location.href = ctx + '/admin/videoForm';
    });

    $('#btnOpenEdit').click(function() {
        const selIds = $grid.jqGrid('getGridParam', 'selarrrow') || [];
        if (selIds.length !== 1) {
            alert('수정할 동영상을 1건만 선택하세요.');
            return;
        }
        const rowData = $grid.jqGrid('getRowData', selIds[0]);
        const seq = rowData.vidSeq || selIds[0];
        location.href = ctx + '/admin/videoForm?vidSeq=' + encodeURIComponent(seq);
    });

    $('#btnDeleteVideo').click(function() {
        const selIds = $grid.jqGrid('getGridParam', 'selarrrow') || [];
        if (!selIds.length) {
            alert('삭제할 동영상을 하나 이상 선택하세요.');
            return;
        }
        if (!confirm('선택한 ' + selIds.length + '건의 동영상을 삭제하시겠습니까?')) {
            return;
        }

        $.ajax({
            url: ctx + '/admin/api/videos/delete',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({ vidSeqList: selIds.map(Number) }),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '삭제되었습니다.');
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '삭제에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('삭제 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });
});
</script>
</body>
</html>