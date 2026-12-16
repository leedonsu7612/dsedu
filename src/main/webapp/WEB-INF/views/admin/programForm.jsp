<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>프로그램 ${empty progSeq ? '등록' : '수정'} - DSEDU ADMIN</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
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

        .wrap { padding: 24px; max-width: 920px; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 22px; }
        .card h2 { margin: 0 0 18px 0; font-size: 20px; }
        .form-row { margin-bottom: 14px; display: flex; flex-direction: column; gap: 6px; }
        .form-row label { font-size: 13px; font-weight: bold; color: #334155; }
        .form-row input, .form-row select, .form-row textarea {
            padding: 9px 11px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px;
            font-family: inherit; color: #1e293b; background: #fff;
        }
        .form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        .btn-group { display: flex; justify-content: flex-end; gap: 8px; margin-top: 20px; }
        .btn {
            height: 36px; padding: 0 16px; border: 1px solid transparent;
            border-radius: 6px; font-size: 13px; font-weight: bold; cursor: pointer;
            text-decoration: none; display: inline-flex; align-items: center; justify-content: center;
        }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }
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
                       class="${fn:contains(currentUri, 'program') ? 'active' : ''}">${m.menuNm}</a>
                </li>
            </c:forEach>
        </ul>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">프로그램관리 &gt; 프로그램 ${empty progSeq ? '등록' : '수정'}</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <h2>프로그램 ${empty progSeq ? '등록' : '수정'}</h2>
                <form id="programForm" onsubmit="return false;">
                    <input type="hidden" id="progSeq" value="${fn:escapeXml(programDetail.progSeq)}" />

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="progCd">프로그램 코드 *</label>
                            <input type="text" id="progCd" maxlength="30"
                                   placeholder="예: PRG_2026_01"
                                   value="${fn:escapeXml(programDetail.progCd)}" required />
                        </div>
                        <div class="form-row">
                            <label for="progType">운영구분 *</label>
                            <c:set var="curType" value="${empty programDetail.progType ? 'ONLINE' : programDetail.progType}" />
                            <select id="progType">
                                <option value="ONLINE" ${curType eq 'ONLINE' ? 'selected' : ''}>온라인 (ONLINE)</option>
                                <option value="OFFLINE" ${curType eq 'OFFLINE' ? 'selected' : ''}>오프라인 (OFFLINE)</option>
                                <option value="HYBRID" ${curType eq 'HYBRID' ? 'selected' : ''}>혼합 (HYBRID)</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="progNm">프로그램명 *</label>
                        <input type="text" id="progNm" maxlength="150"
                               placeholder="예: 실무 역량 강화 과정"
                               value="${fn:escapeXml(programDetail.progNm)}" required />
                    </div>

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="startDt">시작일</label>
                            <input type="date" id="startDt" value="${fn:escapeXml(programDetail.startDt)}" />
                        </div>
                        <div class="form-row">
                            <label for="endDt">종료일</label>
                            <input type="date" id="endDt" value="${fn:escapeXml(programDetail.endDt)}" />
                        </div>
                    </div>

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="instructor">강사/담당자</label>
                            <input type="text" id="instructor" maxlength="100"
                                   placeholder="예: 홍길동 강사"
                                   value="${fn:escapeXml(programDetail.instructor)}" />
                        </div>
                        <div class="form-row">
                            <label for="maxCnt">모집정원</label>
                            <input type="number" id="maxCnt" min="0" max="99999"
                                   placeholder="예: 30"
                                   value="${fn:escapeXml(programDetail.maxCnt)}" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="useYn">사용여부 *</label>
                        <c:set var="curUseYn" value="${empty programDetail.useYn ? 'Y' : programDetail.useYn}" />
                        <select id="useYn">
                            <option value="Y" ${curUseYn eq 'Y' ? 'selected' : ''}>Y</option>
                            <option value="N" ${curUseYn eq 'N' ? 'selected' : ''}>N</option>
                        </select>
                    </div>

                    <div class="form-row">
                        <label for="progDesc">프로그램 개요 및 안내</label>
                        <textarea id="progDesc" rows="4" maxlength="2000"
                                  placeholder="교육 대상, 커리큘럼, 수강 안내 등을 입력하세요."><c:out value="${programDetail.progDesc}" /></textarea>
                    </div>

                    <div class="btn-group">
                        <a href="${pageContext.request.contextPath}/admin/programMng" class="btn btn-secondary">목록으로</a>
                        <button type="button" id="btnSaveProgram" class="btn btn-primary">저장</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';

    $('#btnSaveProgram').click(function() {
        const progCd = ($('#progCd').val() || '').trim();
        const progNm = ($('#progNm').val() || '').trim();
        const startDt = $('#startDt').val() || '';
        const endDt = $('#endDt').val() || '';

        if (!progCd) {
            alert('프로그램 코드를 입력하세요.');
            $('#progCd').focus();
            return;
        }
        if (!progNm) {
            alert('프로그램명을 입력하세요.');
            $('#progNm').focus();
            return;
        }
        if (startDt && endDt && startDt > endDt) {
            alert('종료일은 시작일보다 빠를 수 없습니다.');
            $('#endDt').focus();
            return;
        }

        const maxCntRaw = ($('#maxCnt').val() || '').trim();
        const seqRaw = ($('#progSeq').val() || '').trim();

        const payload = {
            progSeq: seqRaw === '' ? null : seqRaw,
            progCd: progCd,
            progNm: progNm,
            progType: $('#progType').val(),
            startDt: startDt || null,
            endDt: endDt || null,
            instructor: ($('#instructor').val() || '').trim(),
            maxCnt: maxCntRaw === '' ? null : parseInt(maxCntRaw, 10),
            useYn: $('#useYn').val(),
            progDesc: ($('#progDesc').val() || '').trim()
        };

        $.ajax({
            url: ctx + '/admin/api/programs/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '저장되었습니다.');
                    location.href = ctx + '/admin/programMng';
                } else {
                    alert((res && res.message) || '저장에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('저장 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });
});
</script>
</body>
</html>