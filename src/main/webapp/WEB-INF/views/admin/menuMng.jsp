<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8" />
    <title>메뉴 및 권한 관리</title>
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
        .toolbar select, .toolbar button {
            padding: 7px 12px;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            font-size: 13px;
            font-family: 'Malgun Gothic', sans-serif;
        }
        .toolbar button {
            background: #2563eb;
            color: #fff;
            border-color: #2563eb;
            font-weight: bold;
            cursor: pointer;
        }
        .toolbar button:hover { background: #1d4ed8; }
        .toolbar button.btn-del {
            background: #dc2626;
            border-color: #dc2626;
        }
        .toolbar button.btn-del:hover {
            background: #b91c1c;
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
            <div class="top-bar-title">메뉴 및 권한 관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <h2>메뉴 및 권한별 접근 제어 관리</h2>
            <div class="toolbar">
                <span>대상 권한 선택:</span>
                <select id="roleSelect">
                    <option value="ADMIN">관리자 (ADMIN)</option>
                    <option value="USER">일반사용자 (USER)</option>
                </select>
                <button type="button" id="btnAddRow">신규 메뉴 추가</button>
                <button type="button" id="btnSaveRow">선택 행 저장</button>
                <button type="button" id="btnDeleteRow" class="btn-del">선택 행 삭제</button>
            </div>

            <table id="menuGrid"></table>
            <div id="menuPager"></div>
        </div>
    </div>
</div>

<script>
$(function() {
    let lastEditRowId = null;
    const unsavedNewRowIds = new Set();

    function normalizeYn(val) {
        if (val === true || val === "Y" || val === "Yes" || val === "true") return "Y";
        if (typeof val === "string" && val.indexOf('checked') !== -1) return "Y";
        return "N";
    }

    $("#menuGrid").jqGrid({
        url: '/admin/api/menus',
        datatype: 'json',
        mtype: 'GET',
        postData: { roleCd: function() { return $("#roleSelect").val(); } },
        colModel: [
            { label: '메뉴ID', name: 'menuId', width: 90, editable: true, key: true },
            { label: '메뉴명', name: 'menuNm', width: 180, editable: true },
            { label: '메뉴URL', name: 'menuUrl', width: 220, editable: true },
            { label: '구분', name: 'menuType', width: 90, editable: true, edittype: 'select', editoptions: { value: 'ADMIN:ADMIN;USER:USER' } },
            { label: '정렬', name: 'sortOrdr', width: 60, align: 'center', editable: true },
            { label: '사용여부', name: 'useYn', width: 70, align: 'center', editable: true, edittype: 'checkbox', editoptions: { value: 'Y:N' } },
            { label: '조회권한', name: 'readYn', width: 70, align: 'center', editable: true, edittype: 'checkbox', editoptions: { value: 'Y:N' } },
            { label: '쓰기권한', name: 'writeYn', width: 70, align: 'center', editable: true, edittype: 'checkbox', editoptions: { value: 'Y:N' } }
        ],
        pager: '#menuPager',
        rowNum: 20,
        height: 400,
        autowidth: true,
        onSelectRow: function(id) {
            if (lastEditRowId && lastEditRowId !== id) {
                $("#menuGrid").jqGrid('saveRow', lastEditRowId, { url: 'clientArray' });
            }
            lastEditRowId = id;
            $("#menuGrid").jqGrid('editRow', id, true);
        },
        loadComplete: function() {
            lastEditRowId = null;
            unsavedNewRowIds.clear();
        }
    });

    $("#roleSelect").change(function() {
        lastEditRowId = null;
        unsavedNewRowIds.clear();
        $("#menuGrid").trigger("reloadGrid");
    });

    $("#btnAddRow").click(function() {
        if (lastEditRowId) {
            $("#menuGrid").jqGrid('saveRow', lastEditRowId, { url: 'clientArray' });
        }

        const roleCd = $("#roleSelect").val();
        const newId = "M" + Math.floor(100 + Math.random() * 900);
        const newRow = {
            menuId: newId,
            menuNm: "",
            menuUrl: "",
            menuType: roleCd,
            sortOrdr: 1,
            useYn: 'Y',
            readYn: 'Y',
            writeYn: 'N'
        };

        $("#menuGrid").jqGrid('addRowData', newId, newRow, 'last');
        unsavedNewRowIds.add(newId);
        lastEditRowId = newId;
        $("#menuGrid").jqGrid('setSelection', newId, false);
        $("#menuGrid").jqGrid('editRow', newId, true);
    });

    $("#btnSaveRow").click(function() {
        const selId = $("#menuGrid").jqGrid('getGridParam', 'selrow') || lastEditRowId;
        if (!selId) {
            return alert("저장할 행을 선택하세요.");
        }

        $("#menuGrid").jqGrid('setSelection', selId, false);
        $("#menuGrid").jqGrid('saveRow', selId, { url: 'clientArray' });
        lastEditRowId = null;

        const rowData = $("#menuGrid").jqGrid('getRowData', selId);
        rowData.menuId = (rowData.menuId || selId || "").trim();
        rowData.menuNm = (rowData.menuNm || "").trim();
        rowData.menuUrl = (rowData.menuUrl || "").trim();
        rowData.menuType = (rowData.menuType || $("#roleSelect").val() || "ADMIN").trim();
        rowData.sortOrdr = Number(rowData.sortOrdr) || 1;
        rowData.useYn = normalizeYn(rowData.useYn);
        rowData.readYn = normalizeYn(rowData.readYn);
        rowData.writeYn = normalizeYn(rowData.writeYn);
        rowData.roleCd = $("#roleSelect").val();

        if (!rowData.menuId || !rowData.menuNm || !rowData.menuUrl) {
            alert("메뉴ID, 메뉴명, 메뉴URL을 입력하세요.");
            lastEditRowId = selId;
            $("#menuGrid").jqGrid('editRow', selId, true);
            return;
        }

        $.ajax({
            url: '/admin/api/menus/save',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify(rowData),
            success: function(res) {
                unsavedNewRowIds.delete(selId);
                alert((res && res.message) || "메뉴 및 권한이 저장되었습니다.");
                $("#menuGrid").trigger("reloadGrid");
            },
            error: function(xhr) {
                alert("저장 중 오류가 발생했습니다. (HTTP " + xhr.status + ")");
                lastEditRowId = selId;
                $("#menuGrid").jqGrid('editRow', selId, true);
            }
        });
    });
  $("#btnDeleteRow").click(function() {
      const $grid = $("#menuGrid");
      const selId = $grid.jqGrid('getGridParam', 'selrow') || lastEditRowId;
      if (!selId) {
          return alert("삭제할 행을 선택하세요.");
      }

      if (unsavedNewRowIds.has(selId)) {
          $grid.jqGrid('restoreRow', selId);
          $grid.jqGrid('delRowData', selId);
          unsavedNewRowIds.delete(selId);
          if (lastEditRowId === selId) {
              lastEditRowId = null;
          }
          return;
      }

      const rowData = $grid.jqGrid('getRowData', selId);
      let menuId = (rowData && rowData.menuId) ? String(rowData.menuId).trim() : "";
      if (!menuId || menuId.indexOf("<") !== -1) {
          menuId = String(selId).trim();
      }
      const roleCd = ($("#roleSelect").val() || "").trim();

      if (!menuId) {
          return alert("삭제할 메뉴ID를 확인할 수 없습니다.");
      }

      if (!confirm("[" + menuId + "] 메뉴를 삭제하시겠습니까?")) {
          return;
      }

      $.ajax({
          url: '<c:url value="/admin/api/menus/delete"/>',
          type: 'POST',
          contentType: 'application/json',
          dataType: 'json',
          data: JSON.stringify({ menuId: menuId, roleCd: roleCd }),
          success: function(res) {
              if (typeof res === "string") {
                  try {
                      res = JSON.parse(res);
                  } catch (e) {
                      res = {};
                  }
              }

              if (res && res.success === false) {
                  alert(res.message || "메뉴 삭제에 실패했습니다.");
                  return;
              }

              if (lastEditRowId === selId) {
                  $grid.jqGrid('restoreRow', selId);
                  lastEditRowId = null;
              }

              alert((res && res.message) || "삭제되었습니다.");

              const gridDatatype = $grid.jqGrid('getGridParam', 'datatype');
              if (gridDatatype === 'local') {
                  $grid.jqGrid('delRowData', selId);
              } else {
                  $grid.jqGrid('setGridParam', { datatype: 'json' }).trigger("reloadGrid");
              }
          },
          error: function(xhr) {
              const detail = xhr.responseText ? "\n" + xhr.responseText : "";
              alert("삭제 중 오류가 발생했습니다. (HTTP " + xhr.status + ")" + detail);
          }
      });
  });


});
</script>
</body>
</html>