<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>만족도조사관리 - DSEDU ADMIN</title>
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
        .page-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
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

        .grid-panel { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 14px 16px; margin-bottom: 18px; }
        .panel-title { font-size: 15px; font-weight: bold; margin: 0 0 10px 0; color: #0f172a; }

        .modal-backdrop {
            display: none; position: fixed; inset: 0;
            background: rgba(15, 23, 42, 0.5); z-index: 900;
            align-items: center; justify-content: center;
        }
        .modal-box {
            width: 540px; max-width: 92vw; background: #fff; border-radius: 10px;
            padding: 20px 22px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        .modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
        .modal-header h3 { margin: 0; font-size: 17px; }
        .form-row { margin-bottom: 12px; display: flex; flex-direction: column; gap: 5px; }
        .form-row label { font-size: 13px; font-weight: bold; color: #334155; }
        .form-row input, .form-row select, .form-row textarea {
            padding: 8px 10px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px;
        }
        .form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .modal-footer { display: flex; justify-content: flex-end; gap: 8px; margin-top: 16px; }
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
            <div class="top-bar-title">만족도조사관리</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="page-head">
                <h2>만족도조사 목록</h2>
                <div style="display:flex; gap:8px;">
                    <button type="button" id="btnOpenCreate" class="btn btn-success">신규 조사 등록</button>
                    <button type="button" id="btnOpenEdit" class="btn btn-primary">선택 수정</button>
                    <button type="button" id="btnDeleteSurvey" class="btn btn-danger">선택 삭제</button>
                </div>
            </div>

            <div class="toolbar" id="surveySearchToolbar">
                <label for="srchSurveyNm">조사명:</label>
                <input type="text" id="srchSurveyNm" placeholder="만족도조사명" style="width: 200px;" />

                <label for="srchTargetCd">대상구분:</label>
                <select id="srchTargetCd">
                    <option value="">전체</option>
                    <option value="COURSE">과정수강생</option>
                    <option value="SITE">포털전체</option>
                    <option value="INSTRUCTOR">강사평가</option>
                </select>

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
                <table id="surveyGrid"></table>
                <div id="surveyPager"></div>
            </div>

            <div class="grid-panel">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
                    <h3 class="panel-title" style="margin:0;">선택 조사 문항 관리 <span id="selectedSurveyLabel" style="color:#2563eb;"></span></h3>
                    <button type="button" id="btnAddQuestion" class="btn btn-success">문항 추가</button>
                </div>
                <table id="questionGrid"></table>
            </div>
        </div>
    </div>
</div>

<!-- 조사 등록/수정 모달 -->
<div class="modal-backdrop" id="surveyModal">
    <div class="modal-box">
        <div class="modal-header">
            <h3 id="surveyModalTitle">만족도조사 등록</h3>
            <button type="button" id="btnCloseModal" class="btn btn-secondary">닫기</button>
        </div>
        <form id="surveyForm" onsubmit="return false;">
            <input type="hidden" id="surveySeq" name="surveySeq" />
            <div class="form-row">
                <label for="surveyNm">조사명 *</label>
                <input type="text" id="surveyNm" name="surveyNm" maxlength="200" required />
            </div>
            <div class="form-grid-2">
                <div class="form-row">
                    <label for="targetCd">대상구분 *</label>
                    <select id="targetCd" name="targetCd">
                        <option value="COURSE">과정수강생</option>
                        <option value="SITE">포털전체</option>
                        <option value="INSTRUCTOR">강사평가</option>
                    </select>
                </div>
                <div class="form-row">
                    <label for="useYn">사용여부 *</label>
                    <select id="useYn" name="useYn">
                        <option value="Y">Y</option>
                        <option value="N">N</option>
                    </select>
                </div>
            </div>
            <div class="form-grid-2">
                <div class="form-row">
                    <label for="startDt">시작일 *</label>
                    <input type="date" id="startDt" name="startDt" />
                </div>
                <div class="form-row">
                    <label for="endDt">종료일 *</label>
                    <input type="date" id="endDt" name="endDt" />
                </div>
            </div>
            <div class="form-row">
                <label for="surveyDesc">조사 안내문</label>
                <textarea id="surveyDesc" name="surveyDesc" rows="3" maxlength="1000"></textarea>
            </div>
            <div class="modal-footer">
                <button type="button" id="btnCancelModal" class="btn btn-secondary">취소</button>
                <button type="button" id="btnSaveSurvey" class="btn btn-primary">저장</button>
            </div>
        </form>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const $grid = $('#surveyGrid');
    const $qGrid = $('#questionGrid');
    let selectedSurveySeq = null;

    function getSearchParams() {
        return {
            surveyNm: ($('#srchSurveyNm').val() || '').trim(),
            targetCd: $('#srchTargetCd').val() || '',
            useYn: $('#srchUseYn').val() || ''
        };
    }

    $grid.jqGrid({
        url: ctx + '/admin/api/surveys/list',
        datatype: 'json',
        mtype: 'POST',
        ajaxGridOptions: { contentType: 'application/json; charset=UTF-8' },
        serializeGridData: function(postData) {
            const p = getSearchParams();
            p.page = postData.page || 1;
            p.rows = postData.rows || 15;
            return JSON.stringify(p);
        },
        colModel: [
            { label: '조사번호', name: 'surveySeq', width: 80, align: 'center', key: true },
            { label: '조사명', name: 'surveyNm', width: 260, align: 'left' },
            { label: '대상구분', name: 'targetCd', width: 110, align: 'center' },
            { label: '시작일', name: 'startDt', width: 110, align: 'center' },
            { label: '종료일', name: 'endDt', width: 110, align: 'center' },
            { label: '문항수', name: 'questionCnt', width: 80, align: 'right' },
            { label: '응답수', name: 'responseCnt', width: 80, align: 'right' },
            { label: '사용여부', name: 'useYn', width: 85, align: 'center' },
            { label: '등록일시', name: 'regDt', width: 155, align: 'center' }
        ],
        pager: '#surveyPager',
        rowNum: 15,
        rowList: [15, 30, 50],
        viewrecords: true,
        height: 300,
        autowidth: true,
        jsonReader: {
            root: 'rows',
            page: 'page',
            total: 'total',
            records: 'records',
            repeatitems: false,
            id: 'surveySeq'
        },
        onSelectRow: function(rowId) {
            if (!rowId) return;
            const rowData = $grid.jqGrid('getRowData', rowId);
            selectedSurveySeq = rowData.surveySeq || rowId;
            $('#selectedSurveyLabel').text('[' + (rowData.surveyNm || ('#' + selectedSurveySeq)) + ']');
            $('#btnAddQuestion').prop('disabled', false);
            loadQuestions(selectedSurveySeq);
        },
        loadError: function(xhr) {
            alert('만족도조사 목록 조회 오류 (HTTP ' + xhr.status + ')');
        }
    });

    $qGrid.jqGrid({
        datatype: 'local',
        data: [],
        colModel: [
            { label: '문항번호', name: 'questionSeq', width: 80, align: 'center', key: true },
            { label: '순서', name: 'sortOrd', width: 70, align: 'center' },
            { label: '문항유형', name: 'questionType', width: 110, align: 'center' },
            { label: '문항내용', name: 'questionText', width: 380, align: 'left' },
            { label: '필수여부', name: 'requiredYn', width: 85, align: 'center' }
        ],
        height: 180,
        autowidth: true,
        rowNum: 50
    });

    function loadQuestions(surveySeq) {
        $.ajax({
            url: ctx + '/admin/api/surveys/' + encodeURIComponent(surveySeq) + '/questions',
            type: 'GET',
            dataType: 'json',
            success: function(res) {
                const list = (res && Array.isArray(res.list)) ? res.list : [];
                $qGrid.jqGrid('clearGridData').jqGrid('setGridParam', { data: list }).trigger('reloadGrid');
            },
            error: function(xhr) {
                alert('문항 목록 조회 오류 (HTTP ' + xhr.status + ')');
            }
        });
    }

    function openModal(mode, rowData) {
        $('#surveyForm')[0].reset();
        if (mode === 'edit') {
            $('#surveyModalTitle').text('만족도조사 수정');
            $('#surveySeq').val(rowData.surveySeq);
            $('#surveyNm').val(rowData.surveyNm);
            $('#targetCd').val(rowData.targetCd || 'COURSE');
            $('#useYn').val(rowData.useYn || 'Y');
            $('#startDt').val((rowData.startDt || '').substring(0, 10));
            $('#endDt').val((rowData.endDt || '').substring(0, 10));
            $('#surveyDesc').val(rowData.surveyDesc || '');
        } else {
            $('#surveyModalTitle').text('만족도조사 등록');
            $('#surveySeq').val('');
        }
        $('#surveyModal').css('display', 'flex');
    }

    function closeModal() {
        $('#surveyModal').hide();
    }

    $('#btnSearch').click(function() {
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#btnReset').click(function() {
        $('#srchSurveyNm, #srchTargetCd, #srchUseYn').val('');
        $grid.jqGrid('setGridParam', { page: 1, datatype: 'json' }).trigger('reloadGrid');
    });

    $('#btnOpenCreate').click(function() {
        openModal('create', null);
    });

    $('#btnOpenEdit').click(function() {
        const selId = $grid.jqGrid('getGridParam', 'selrow');
        if (!selId) {
            alert('수정할 만족도조사를 선택하세요.');
            return;
        }
        openModal('edit', $grid.jqGrid('getRowData', selId));
    });

    $('#btnCloseModal, #btnCancelModal').click(closeModal);

    $('#btnSaveSurvey').click(function() {
        const surveyNm = ($('#surveyNm').val() || '').trim();
        if (!surveyNm) {
            alert('조사명을 입력하세요.');
            $('#surveyNm').focus();
            return;
        }
        const payload = {
            surveySeq: $('#surveySeq').val() || null,
            surveyNm: surveyNm,
            targetCd: $('#targetCd').val(),
            useYn: $('#useYn').val(),
            startDt: $('#startDt').val(),
            endDt: $('#endDt').val(),
            surveyDesc: ($('#surveyDesc').val() || '').trim()
        };

        $.ajax({
            url: ctx + '/admin/api/surveys/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '저장되었습니다.');
                    closeModal();
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '저장에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('저장 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    $('#btnDeleteSurvey').click(function() {
        const selId = $grid.jqGrid('getGridParam', 'selrow');
        if (!selId) {
            alert('삭제할 만족도조사를 선택하세요.');
            return;
        }
        if (!confirm('선택한 만족도조사를 삭제하시겠습니까?')) {
            return;
        }
        $.ajax({
            url: ctx + '/admin/api/surveys/delete',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({ surveySeq: selId }),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '삭제되었습니다.');
                    selectedSurveySeq = null;
                    $('#selectedSurveyLabel').text('');
                    $('#btnAddQuestion').prop('disabled', true);
                    $qGrid.jqGrid('clearGridData');
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '삭제에 실패했습니다.');
                }
            }
        });
    });

    $(document).off('click', '#btnAddQuestion').on('click', '#btnAddQuestion', function() {

        const activeSeq = selectedSurveySeq || $grid.jqGrid('getGridParam', 'selrow');
        if (!activeSeq) {
            alert("먼저 만족도조사 목록에서 조사를 선택하세요.");
            return;
        }

        const qText = prompt('추가할 문항 내용을 입력하세요.');
        if (!qText || !qText.trim()) return;

        const nextSortOrd = ($qGrid.jqGrid('getGridParam', 'records') || 0) + 1;

        $.ajax({
            url: ctx + '/admin/api/surveys/' + encodeURIComponent(activeSeq) + '/questions',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({
                surveySeq: Number(activeSeq),
                questionText: qText.trim(),
                questionType: 'SCALE_5',
                requiredYn: 'Y',
                sortOrd: nextSortOrd
            }),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '문항이 추가되었습니다.');
                    selectedSurveySeq = activeSeq;
                    loadQuestions(activeSeq);
                    $grid.trigger('reloadGrid');
                } else {
                    alert((res && res.message) || '문항 추가 실패');
                }
            },
            error: function(xhr) {
                alert('문항 추가 요청 오류 (HTTP ' + xhr.status + ')');
            }
        });
    });
});
</script>
</body>
</html>