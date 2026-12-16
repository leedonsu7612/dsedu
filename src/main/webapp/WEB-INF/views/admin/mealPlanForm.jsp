<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>식단 ${empty mealSeq ? '등록' : '수정'} - DSEDU ADMIN</title>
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
                       class="${fn:contains(currentUri, 'mealPlan') ? 'active' : ''}">${m.menuNm}</a>
                </li>
            </c:forEach>
        </ul>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">식단관리 &gt; 식단 ${empty mealSeq ? '등록' : '수정'}</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <h2>식단 ${empty mealSeq ? '등록' : '수정'}</h2>
                <form id="mealForm" onsubmit="return false;">
                    <input type="hidden" id="mealSeq" value="${fn:escapeXml(mealDetail.mealSeq)}" />

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="mealDt">식단일자 *</label>
                            <input type="date" id="mealDt" value="${fn:escapeXml(mealDetail.mealDt)}" required />
                        </div>
                        <div class="form-row">
                            <label for="mealType">식사구분 *</label>
                            <c:set var="curType" value="${empty mealDetail.mealType ? 'LUNCH' : mealDetail.mealType}" />
                            <select id="mealType">
                                <option value="BREAKFAST" ${curType eq 'BREAKFAST' ? 'selected' : ''}>조식 (BREAKFAST)</option>
                                <option value="LUNCH" ${curType eq 'LUNCH' ? 'selected' : ''}>중식 (LUNCH)</option>
                                <option value="DINNER" ${curType eq 'DINNER' ? 'selected' : ''}>석식 (DINNER)</option>
                                <option value="SNACK" ${curType eq 'SNACK' ? 'selected' : ''}>간식 (SNACK)</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="mealTitle">식단명 (코너명) *</label>
                        <input type="text" id="mealTitle" maxlength="150"
                               placeholder="예: 한식 정식 / 특식"
                               value="${fn:escapeXml(mealDetail.mealTitle)}" required />
                    </div>

                    <div class="form-row">
                        <label for="menuItems">메뉴 구성 *</label>
                        <textarea id="menuItems" rows="4" maxlength="1000"
                                  placeholder="예: 현미밥, 된장찌개, 제육볶음, 배추김치" required><c:out value="${mealDetail.menuItems}" /></textarea>
                    </div>

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="kcal">열량 (kcal)</label>
                            <input type="number" id="kcal" min="0" max="9999"
                                   placeholder="예: 750"
                                   value="${fn:escapeXml(mealDetail.kcal)}" />
                        </div>
                        <div class="form-row">
                            <label for="useYn">사용여부 *</label>
                            <c:set var="curUseYn" value="${empty mealDetail.useYn ? 'Y' : mealDetail.useYn}" />
                            <select id="useYn">
                                <option value="Y" ${curUseYn eq 'Y' ? 'selected' : ''}>Y</option>
                                <option value="N" ${curUseYn eq 'N' ? 'selected' : ''}>N</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="allergyInfo">알레르기 및 비고</label>
                        <input type="text" id="allergyInfo" maxlength="300"
                               placeholder="예: 대두, 밀, 돼지고기 포함"
                               value="${fn:escapeXml(mealDetail.allergyInfo)}" />
                    </div>

                    <div class="btn-group">
                        <a href="${pageContext.request.contextPath}/admin/mealPlanMng" class="btn btn-secondary">목록으로</a>
                        <button type="button" id="btnSaveMeal" class="btn btn-primary">저장</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';

    if (!$('#mealDt').val()) {
        $('#mealDt').val(new Date().toISOString().substring(0, 10));
    }

    $('#btnSaveMeal').click(function() {
        const mealDt = $('#mealDt').val();
        const mealTitle = ($('#mealTitle').val() || '').trim();
        const menuItems = ($('#menuItems').val() || '').trim();

        if (!mealDt) {
            alert('식단일자를 선택하세요.');
            $('#mealDt').focus();
            return;
        }
        if (!mealTitle) {
            alert('식단명을 입력하세요.');
            $('#mealTitle').focus();
            return;
        }
        if (!menuItems) {
            alert('메뉴 구성을 입력하세요.');
            $('#menuItems').focus();
            return;
        }

        const kcalRaw = ($('#kcal').val() || '').trim();
        const seqRaw = ($('#mealSeq').val() || '').trim();
        const payload = {
            mealSeq: seqRaw === '' ? null : seqRaw,
            mealDt: mealDt,
            mealType: $('#mealType').val(),
            mealTitle: mealTitle,
            menuItems: menuItems,
            kcal: kcalRaw === '' ? null : parseInt(kcalRaw, 10),
            useYn: $('#useYn').val(),
            allergyInfo: ($('#allergyInfo').val() || '').trim()
        };

        $.ajax({
            url: ctx + '/admin/api/meals/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),

            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '저장되었습니다.');
                    location.href = ctx + '/admin/mealPlanMng';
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