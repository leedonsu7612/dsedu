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
        .toolbar button.btn-sub {
            border-color: #475569;
            background: #475569;
        }
        .toolbar button.btn-sub:hover { background: #334155; }
        .toolbar button.btn-danger {
            border-color: #dc2626;
            background: #dc2626;
        }
        .toolbar button.btn-danger:hover { background: #b91c1c; }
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
                    <div>
                        <button type="button" class="btn-sub" id="btnAddGrp">그룹 추가</button>
                        <button type="button" id="btnSaveGrp">그룹 저장</button>
                        <button type="button" class="btn-danger" id="btnDeleteGrp">그룹 삭제</button>
                    </div>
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
                        <button type="button" class="btn-danger" id="btnDeleteDtl">상세코드 삭제</button>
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
    let editingGrpId = "";
    let editingDtlId = "";
    let isNewGrpRow = false;

    function configureGrpEditable(allowGrpCdEdit, allowRowEdit) {
        $("#grpGrid").jqGrid('setColProp', 'grpCd', { editable: allowGrpCdEdit });
        $("#grpGrid").jqGrid('setColProp', 'grpNm', { editable: allowRowEdit });
        $("#grpGrid").jqGrid('setColProp', 'useYn', { editable: allowRowEdit });
    }

    function cancelGrpEditing() {
        if (editingGrpId) {
            if (isNewGrpRow) {
                $("#grpGrid").jqGrid('delRowData', editingGrpId);
            } else {
                $("#grpGrid").jqGrid('restoreRow', editingGrpId);
            }
        }
        editingGrpId = "";
        isNewGrpRow = false;
        configureGrpEditable(false, false);
    }

    function startEditExistingGrp(grpCd) {
        if (!grpCd) return;
        if (editingGrpId && editingGrpId !== grpCd) {
            cancelGrpEditing();
        }
        isNewGrpRow = false;
        editingGrpId = grpCd;
        configureGrpEditable(false, true);
        $("#grpGrid").jqGrid('editRow', grpCd, true);
    }

    $("#grpGrid").jqGrid({
        url: '/admin/api/code/groups',
        datatype: 'json',
        mtype: 'GET',
        colModel: [
            { label: '그룹코드', name: 'grpCd', width: 110, key: true, editable: false },
            { label: '그룹명', name: 'grpNm', width: 160, editable: false },
            { label: '사용', name: 'useYn', width: 65, align: 'center', editable: false, edittype: 'select', editoptions: { value: 'Y:Y;N:N' } }
        ],
        pager: '#grpPager',
        rowNum: 15,
        height: 360,
        autowidth: true,
        onSelectRow: function(grpCd) {
            if (isNewGrpRow && editingGrpId && editingGrpId !== grpCd) {
                cancelGrpEditing();
            }
            currentGrpCd = grpCd;
            $("#selectedGrpLabel").text("[" + grpCd + "]");

            startEditExistingGrp(grpCd);

            editingDtlId = "";
            $("#dtlGrid").jqGrid('setGridParam', {
                url: '/admin/api/code/details',
                postData: { grpCd: currentGrpCd },
                datatype: 'json'
            }).trigger("reloadGrid");
        },
        loadComplete: function(data) {
            configureGrpEditable(false, false);
            editingGrpId = "";
            isNewGrpRow = false;

            if (data && data.length > 0) {
                const existsCurrent = currentGrpCd && data.some(function(row) {
                    return String(row.grpCd) === String(currentGrpCd);
                });
                const targetId = existsCurrent ? currentGrpCd : data[0].grpCd;

                currentGrpCd = targetId;
                $("#selectedGrpLabel").text("[" + targetId + "]");
                $("#grpGrid").jqGrid('setSelection', targetId, false);
                editingDtlId = "";
                $("#dtlGrid").jqGrid('setGridParam', {
                    url: '/admin/api/code/details',
                    postData: { grpCd: currentGrpCd },
                    datatype: 'json'
                }).trigger("reloadGrid");
            } else {
                currentGrpCd = "";
                editingDtlId = "";
                $("#selectedGrpLabel").text("");
                $("#dtlGrid").jqGrid('setGridParam', {
                    postData: { grpCd: "" },
                    datatype: 'local'
                }).jqGrid('clearGridData').trigger("reloadGrid");
            }
        }
    });

    $("#btnAddGrp").click(function() {
        cancelGrpEditing();

        const newGrpCd = "GRP_" + Math.floor(10 + Math.random() * 89);
        isNewGrpRow = true;
        editingGrpId = newGrpCd;

        configureGrpEditable(true, true);
        $("#grpGrid").jqGrid('addRowData', newGrpCd, {
            grpCd: newGrpCd,
            grpNm: '',
            useYn: 'Y'
        }, 'first');
        $("#grpGrid").jqGrid('setSelection', newGrpCd, false);
        $("#grpGrid").jqGrid('editRow', newGrpCd, true);
    });

    $("#btnSaveGrp").click(function() {
        const selId = $("#grpGrid").jqGrid('getGridParam', 'selrow');
        const targetId = selId || editingGrpId;
        if (!targetId) {
            return alert("추가하거나 수정할 코드 그룹 행을 선택하세요.");
        }

        $("#grpGrid").jqGrid('saveRow', targetId, { url: 'clientArray' });
        const rowData = $("#grpGrid").jqGrid('getRowData', targetId);
        rowData.grpCd = $.trim(isNewGrpRow ? rowData.grpCd : (rowData.grpCd || targetId));
        rowData.grpNm = $.trim(rowData.grpNm);
        rowData.useYn = rowData.useYn || 'Y';
        rowData.isNew = isNewGrpRow;

        if (!rowData.grpCd) {
            $("#grpGrid").jqGrid('editRow', targetId, true);
            return alert("그룹코드를 입력하세요.");
        }
        if (!rowData.grpNm) {
            $("#grpGrid").jqGrid('editRow', targetId, true);
            return alert("그룹명을 입력하세요.");
        }

        $.ajax({
            url: '/admin/api/code/groups/save',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(rowData),
            success: function() {
                alert(isNewGrpRow ? "새 코드 그룹이 등록되었습니다." : "코드 그룹이 수정되었습니다.");
                currentGrpCd = rowData.grpCd;
                editingGrpId = "";
                isNewGrpRow = false;
                configureGrpEditable(false, false);
                $("#selectedGrpLabel").text("[" + currentGrpCd + "]");
                $("#grpGrid").trigger("reloadGrid");
            },
            error: function(xhr) {
                $("#grpGrid").jqGrid('editRow', targetId, true);
                const msg = (xhr.responseJSON && xhr.responseJSON.message)
                    ? xhr.responseJSON.message
                    : "코드 그룹 저장 중 오류가 발생했습니다.";
                alert(msg);
            }
        });
    });

    $("#btnDeleteGrp").click(function() {
        const selId = $("#grpGrid").jqGrid('getGridParam', 'selrow');
        const targetId = selId || editingGrpId || currentGrpCd;
        if (!targetId) {
            return alert("삭제할 코드 그룹을 선택하세요.");
        }

        if (isNewGrpRow && targetId === editingGrpId) {
            $("#grpGrid").jqGrid('delRowData', targetId);
            editingGrpId = "";
            isNewGrpRow = false;
            configureGrpEditable(false, false);
            return;
        }

        const rowData = $("#grpGrid").jqGrid('getRowData', targetId);
        const grpCd = $.trim((rowData && rowData.grpCd) ? rowData.grpCd : targetId);
        if (!grpCd) {
            return alert("삭제할 그룹코드가 없습니다.");
        }

        if (!confirm("[" + grpCd + "] 코드 그룹을 삭제하시겠습니까?")) {
            return;
        }

        $.ajax({
            url: '/admin/api/code/groups/delete',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify({ grpCd: grpCd }),
            success: function(res) {
                alert((res && res.message) ? res.message : "코드 그룹이 삭제되었습니다.");
                if (currentGrpCd === grpCd) {
                    currentGrpCd = "";
                    $("#selectedGrpLabel").text("");
                }
                editingGrpId = "";
                isNewGrpRow = false;
                configureGrpEditable(false, false);

                $("#grpGrid").jqGrid('setGridParam', {
                    datatype: 'json',
                    page: 1
                }).trigger("reloadGrid");
            },
            error: function(xhr) {
                const msg = (xhr.responseJSON && xhr.responseJSON.message)
                    ? xhr.responseJSON.message
                    : "코드 그룹 삭제 중 오류가 발생했습니다.";
                alert(msg);
            }
        });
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
            if (editingDtlId && editingDtlId !== id) {
                $("#dtlGrid").jqGrid('restoreRow', editingDtlId);
            }
            editingDtlId = id;
            $("#dtlGrid").jqGrid('editRow', id, true);
        }
    });

    $("#btnAddDtl").click(function() {
        if (!currentGrpCd) return alert("먼저 좌측에서 코드 그룹을 선택하세요.");

        if (editingDtlId) {
            $("#dtlGrid").jqGrid('restoreRow', editingDtlId);
        }

        const newCode = "NEW_" + Math.floor(10 + Math.random() * 89);
        editingDtlId = newCode;

        $("#dtlGrid").jqGrid('addRowData', newCode, {
            grpCd: currentGrpCd, dtlCd: newCode, dtlNm: '', sortOrdr: 1, useYn: 'Y'
        }, 'first');
        $("#dtlGrid").jqGrid('setSelection', newCode, false);
        $("#dtlGrid").jqGrid('editRow', newCode, true);
    });

    $("#btnSaveDtl").click(function() {
        if (!currentGrpCd) {
            return alert("먼저 좌측에서 코드 그룹을 선택하세요.");
        }

        const selId = $("#dtlGrid").jqGrid('getGridParam', 'selrow');
        const activeRowId = $("#dtlGrid").find("tr:has(input, select)").first().attr("id");
        const targetId = selId || editingDtlId || activeRowId;

        if (!targetId) {
            return alert("저장할 상세코드 행을 선택하세요.");
        }

        // 편집 중인 input / select 값을 직접 우선 추출
        const $tr = $("#dtlGrid").find("tr#" + $.jgrid.jqID(targetId));
        const inputDtlCd = $tr.find("input[name='dtlCd']").val();
        const inputDtlNm = $tr.find("input[name='dtlNm']").val();
        const inputSortOrdr = $tr.find("input[name='sortOrdr']").val();
        const inputUseYn = $tr.find("select[name='useYn']").val();

        $("#dtlGrid").jqGrid('saveRow', targetId, { url: 'clientArray' });

        // saveRow 이후 key 값이 바뀌었을 수 있으므로 selId 또는 새 키로 행 조회
        const updatedSelId = $("#dtlGrid").jqGrid('getGridParam', 'selrow') || inputDtlCd || targetId;
        const rowData = $("#dtlGrid").jqGrid('getRowData', updatedSelId) || {};

        const dtlCd = $.trim(inputDtlCd !== undefined ? inputDtlCd : (rowData.dtlCd || targetId));
        const dtlNm = $.trim(inputDtlNm !== undefined ? inputDtlNm : (rowData.dtlNm || ""));
        const sortOrdrRaw = inputSortOrdr !== undefined ? inputSortOrdr : (rowData.sortOrdr || "1");
        const useYn = $.trim(inputUseYn !== undefined ? inputUseYn : (rowData.useYn || "Y"));

        if (!dtlCd) {
            editingDtlId = updatedSelId;
            $("#dtlGrid").jqGrid('editRow', updatedSelId, true);
            return alert("상세코드를 입력하세요.");
        }
        if (!dtlNm) {
            editingDtlId = updatedSelId;
            $("#dtlGrid").jqGrid('editRow', updatedSelId, true);
            return alert("상세코드명을 입력하세요.");
        }

        const payload = {
            grpCd: $.trim(currentGrpCd),
            dtlCd: dtlCd,
            dtlNm: dtlNm,
            sortOrdr: Number(sortOrdrRaw) || 1,
            useYn: useYn || "Y"
        };

        $.ajax({
            url: '/admin/api/code/details/save',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(payload),
            success: function(res) {
                if (res && res.success === false) {
                    return alert(res.message || "상세코드 저장에 실패했습니다.");
                }
                editingDtlId = "";
                alert((res && res.message) ? res.message : "상세코드가 저장되었습니다.");
                $("#dtlGrid").jqGrid('setGridParam', {
                    url: '/admin/api/code/details',
                    postData: { grpCd: currentGrpCd },
                    datatype: 'json'
                }).trigger("reloadGrid");
            },
            error: function(xhr) {
                editingDtlId = updatedSelId;
                $("#dtlGrid").jqGrid('editRow', updatedSelId, true);
                const msg = (xhr.responseJSON && xhr.responseJSON.message)
                    ? xhr.responseJSON.message
                    : "상세코드 저장 중 오류가 발생했습니다. (HTTP " + xhr.status + ")";
                alert(msg);
            }
        });
    });

    $("#btnDeleteDtl").click(function() {
        const selId = $("#dtlGrid").jqGrid('getGridParam', 'selrow') || editingDtlId;
        if (!selId) {
            return alert("삭제할 상세코드 행을 선택하세요.");
        }

        $("#dtlGrid").jqGrid('restoreRow', selId);
        const rowData = $("#dtlGrid").jqGrid('getRowData', selId);
        const grpCd = $.trim((rowData && rowData.grpCd) ? rowData.grpCd : currentGrpCd);
        const dtlCd = $.trim((rowData && rowData.dtlCd) ? rowData.dtlCd : selId);

        if (!grpCd || !dtlCd) {
            return alert("삭제할 상세코드 정보가 없습니다.");
        }

        if (!confirm("[" + grpCd + " / " + dtlCd + "] 상세코드를 삭제하시겠습니까?")) {
            return;
        }

        $.ajax({
            url: '/admin/api/code/details/delete',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify({ grpCd: grpCd, dtlCd: dtlCd }),
            success: function(res) {
                editingDtlId = "";
                alert((res && res.message) ? res.message : "상세코드가 삭제되었습니다.");
                $("#dtlGrid").trigger("reloadGrid");
            },
            error: function(xhr) {
                const msg = (xhr.responseJSON && xhr.responseJSON.message)
                    ? xhr.responseJSON.message
                    : "상세코드 삭제 중 오류가 발생했습니다.";
                alert(msg);
            }
        });
    });
});
</script>
</body>
</html>