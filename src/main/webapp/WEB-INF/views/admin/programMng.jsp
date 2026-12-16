<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>프로그램관리 - DSEDU ADMIN</title>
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
            <div class="top-bar-title">프로그램관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="page-head">
                <h2>프로그램 목록</h2>
                <div style="display:flex; gap:8px; flex-wrap:wrap;">
                    <button type="button" id="btnOpenCreate" class="btn btn-success">프로그램 등록</button>
                    <button type="button" id="btnOpenEdit" class="btn btn-primary">선택 수정</button>
                    <button type="button" id="btnDeleteProgram" class="btn btn-danger">선택 삭제</button>
                    <button type="button" id="btnExcelDownload" class="btn btn-secondary">엑셀 다운로드</button>
                    <button type="button" id="btnExcelUpload" class="btn btn-primary">엑셀 업로드</button>
                    <input type="file" id="programExcelFileInput" accept=".xlsx" style="display:none;" />
                </div>
            </div>

            <div class="toolbar" id="programSearchToolbar">
                <label for="srchStartDt">시작일:</label>
                <input type="date" id="srchStartDt" />

                <label for="srchEndDt">종료일:</label>
                <input type="date" id="srchEndDt" />

                <label for="srchProgType">운영구분:</label>
                <select id="srchProgType">
                    <option value="">전체</option>
                    <option value="ONLINE">온라인</option>
                    <option value="OFFLINE">오프라인</option>
                    <option value="HYBRID">혼합(온/오프)</option>
                </select>

                <label for="srchKeyword">검색어:</label>
                <input type="text" id="srchKeyword" placeholder="코드/프로그램명/강사" style="width: 190px;" />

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
                <table id="programGrid"></table>
                <div id="programPager"></div>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const $grid = $('#programGrid');

    function formatProgType(cellVal) {
        const map = {
            ONLINE: '온라인',
            OFFLINE: '오프라인',
            HYBRID: '혼합(온/오프)'
        };
        return map[cellVal] || cellVal || '';
    }

    function getSearchParams() {
        return {
            startDt: $('#srchStartDt').val() || '',
            endDt: $('#srchEndDt').val() || '',
            progType: $('#srchProgType').val() || '',
            keyword: ($('#srchKeyword').val() || '').trim(),
            useYn: $('#srchUseYn').val() || ''
        };
    }

    $grid.jqGrid({
        url: ctx + '/admin/api/programs/list',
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
            { label: '번호', name: 'progSeq', width: 70, align: 'center', key: true },
            { label: '프로그램코드', name: 'progCd', width: 130, align: 'center' },
            { label: '프로그램명', name: 'progNm', width: 240, align: 'left' },
            { label: '구분코드', name: 'progType', hidden: true },
            {
                label: '운영구분', name: 'progTypeNm', width: 110, align: 'center',
                formatter: function(val, opts, row) {
                    return formatProgType(row.progType);
                }
            },
            { label: '시작일', name: 'startDt', width: 110, align: 'center' },
            { label: '종료일', name: 'endDt', width: 110, align: 'center' },
            { label: '강사/담당자', name: 'instructor', width: 120, align: 'center' },
            { label: '정원', name: 'maxCnt', width: 80, align: 'right' },
            { label: '사용여부', name: 'useYn', width: 80, align: 'center' },
            { label: '등록일시', name: 'regDt', width: 150, align: 'center' }
        ],
        pager: '#programPager',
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
            id: 'progSeq'
        },
        ondblClickRow: function(rowId) {
            if (!rowId) return;
            const rowData = $grid.jqGrid('getRowData', rowId);
            const seq = rowData.progSeq || rowId;
            location.href = ctx + '/admin/programForm?progSeq=' + encodeURIComponent(seq);
        },
        loadError: function(xhr) {
            alert('프로그램 목록 조회 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
        }
    });

    $('#btnSearch').click(function() {
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#btnReset').click(function() {
        $('#srchStartDt, #srchEndDt, #srchProgType, #srchKeyword, #srchUseYn').val('');
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#programSearchToolbar input').keydown(function(e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
        }
    });

    $('#btnOpenCreate').click(function() {
        location.href = ctx + '/admin/programForm';
    });

    $('#btnOpenEdit').click(function() {
        const selIds = $grid.jqGrid('getGridParam', 'selarrrow') || [];
        if (selIds.length !== 1) {
            alert('수정할 프로그램을 1건만 선택하세요.');
            return;
        }
        const rowData = $grid.jqGrid('getRowData', selIds[0]);
        const seq = rowData.progSeq || selIds[0];
        location.href = ctx + '/admin/programForm?progSeq=' + encodeURIComponent(seq);
    });

    $('#btnExcelUpload').click(function() {
        $('#programExcelFileInput').val('').click();
    });

    $('#programExcelFileInput').change(function() {
        const file = this.files && this.files[0];
        if (!file) return;

        const formData = new FormData();
        formData.append('file', file);

        $.ajax({
            url: ctx + '/admin/api/programs/excel/upload',
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    let msg = res.message || '엑셀 업로드가 완료되었습니다.';
                    if (Array.isArray(res.errors) && res.errors.length > 0) {
                        msg += '\n\n[제외/오류 내역]\n' + res.errors.join('\n');
                    }
                    alert(msg);
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '엑셀 업로드에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('엑셀 업로드 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    $('#btnExcelDownload').click(function() {
        const p = getSearchParams();
        const qs = new URLSearchParams(p).toString();
        location.href = ctx + '/admin/api/programs/excel/download' + (qs ? ('?' + qs) : '');
    });


    $('#btnDeleteProgram').click(function() {
        const selIds = $grid.jqGrid('getGridParam', 'selarrrow') || [];
        if (!selIds.length) {
            alert('삭제할 프로그램을 하나 이상 선택하세요.');
            return;
        }
        if (!confirm('선택한 ' + selIds.length + '건의 프로그램을 삭제하시겠습니까?')) {
            return;
        }

        $.ajax({
            url: ctx + '/admin/api/programs/delete',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({ progSeqList: selIds.map(Number) }),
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