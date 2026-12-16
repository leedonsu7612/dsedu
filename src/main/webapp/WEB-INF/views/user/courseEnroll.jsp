<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>수강신청 등록 - DSEDU</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f1f5f9; color: #0f172a; }
        .wrap { max-width: 820px; margin: 0 auto; padding: 28px 20px; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 24px; }
        .page-title { margin: 0 0 6px 0; font-size: 22px; font-weight: 800; }
        .page-sub { margin: 0 0 20px 0; font-size: 13px; color: #64748b; }

        .alert-err {
            background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c;
            padding: 12px 14px; border-radius: 8px; font-size: 13px; font-weight: 700; margin-bottom: 16px;
        }

        .course-summary {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px;
            padding: 16px; margin-bottom: 20px;
        }
        .course-name { font-size: 17px; font-weight: 800; margin: 0 0 10px 0; color: #0f172a; }
        .meta-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px 16px; font-size: 13px; }
        .meta-item span.k { color: #64748b; font-weight: 700; margin-right: 6px; }

        .form-group { margin-bottom: 16px; }
        .form-group label.lbl { display: block; font-size: 13px; font-weight: 700; color: #334155; margin-bottom: 6px; }
        .radio-row { display: flex; gap: 20px; align-items: center; padding: 6px 0; }
        .radio-opt { display: inline-flex; align-items: center; gap: 6px; font-size: 14px; cursor: pointer; }
        .radio-opt input:disabled + span { color: #94a3b8; text-decoration: line-through; }

        input[type="text"] {
            width: 100%; height: 38px; padding: 0 12px; border: 1px solid #cbd5e1;
            border-radius: 8px; font-size: 13px; color: #0f172a; background: #fff;
        }
        input[type="text"]:focus { outline: none; border-color: #2563eb; }

        .btn-bar { display: flex; justify-content: flex-end; gap: 10px; margin-top: 22px; flex-wrap: wrap; }
        .btn {
            height: 38px; padding: 0 18px; border: none; border-radius: 8px;
            font-size: 13px; font-weight: 700; cursor: pointer; text-decoration: none;
            display: inline-flex; align-items: center; justify-content: center;
        }
        .btn-secondary { background: #e2e8f0; color: #1e293b; }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-success { background: #059669; color: #fff; }

        @media (max-width: 640px) {
            .meta-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="allowedType" value="${empty course.classType ? 'ONLINE' : fn:toUpperCase(course.classType)}" />
<c:set var="resolvedCourseId"
       value="${not empty course.courseId ? course.courseId
              : (not empty course.courseSeq ? course.courseSeq
              : (not empty course.COURSE_ID ? course.COURSE_ID
              : (not empty course.COURSE_SEQ ? course.COURSE_SEQ : param.courseId)))}" />
<c:set var="resolvedCapacity"
       value="${not empty course.maxCnt ? course.maxCnt
              : (not empty course.capacity ? course.capacity : course.MAX_CNT)}" />

<div class="wrap">
    <div class="card">
        <h1 class="page-title">수강신청 등록</h1>
        <p class="page-sub">수강 방식을 확인한 뒤 신청을 완료해 주세요.</p>

        <c:if test="${not empty enrollErrorMsg}">
            <div class="alert-err">${enrollErrorMsg}</div>
        </c:if>

        <div class="course-summary">
            <h2 class="course-name"><c:out value="${course.courseNm}" /></h2>
            <div class="meta-grid">
                <div class="meta-item"><span class="k">과정 번호</span><c:out value="${resolvedCourseId}" /></div>
                <div class="meta-item"><span class="k">운영 형태</span><c:out value="${allowedType}" /></div>
                <div class="meta-item"><span class="k">기본 교육장소</span><c:out value="${empty course.eduPlace ? '-' : course.eduPlace}" /></div>
                <div class="meta-item"><span class="k">정원</span><c:out value="${empty resolvedCapacity ? '제한 없음' : resolvedCapacity}" /></div>
            </div>
        </div>

        <form id="courseEnrollForm" action="${ctx}/user/courseEnroll" method="post">
            <input type="hidden" id="courseId" name="courseId" value="<c:out value='${resolvedCourseId}' />" />

            <div class="form-group">
                <label class="lbl">수강 방식 선택 *</label>
                <div class="radio-row">
                    <label class="radio-opt">
                        <input type="radio" id="typeOnline" name="classType" value="ONLINE"
                               <c:if test="${allowedType eq 'OFFLINE'}">disabled</c:if>
                               <c:if test="${allowedType ne 'OFFLINE'}">checked</c:if> />
                        <span>온라인 (ONLINE)</span>
                    </label>
                    <label class="radio-opt">
                        <input type="radio" id="typeOffline" name="classType" value="OFFLINE"
                               <c:if test="${allowedType eq 'ONLINE'}">disabled</c:if>
                               <c:if test="${allowedType eq 'OFFLINE'}">checked</c:if> />
                        <span>오프라인 (OFFLINE)</span>
                    </label>
                </div>
            </div>

            <div class="form-group" id="eduPlaceGroup" style="display:none;">
                <label class="lbl" for="eduPlace">오프라인 교육장소 *</label>
                <input type="text" id="eduPlace" name="eduPlace" maxlength="200"
                       value="<c:out value='${course.eduPlace}' />"
                       placeholder="예: 서울 중구 교육센터 302호" />
            </div>

            <div class="btn-bar">
                <a href="${ctx}/user/courseList" class="btn btn-secondary">목록으로</a>
                <button type="button" id="btnAjaxEnroll" class="btn btn-success">AJAX 바로 신청</button>
                <button type="submit" id="btnFormEnroll" class="btn btn-primary">신청 등록</button>
            </div>
        </form>
    </div>
</div>

<script>
jQuery(function($) {
    const ctx = '${ctx}';

    function resolveCourseId() {
        let cid = $.trim($('#courseId').val());
        if (!cid || cid === 'null' || cid === 'undefined') {
            const urlParams = new URLSearchParams(window.location.search);
            cid = $.trim(urlParams.get('courseId') || urlParams.get('courseSeq') || '');
            if (cid) {
                $('#courseId').val(cid);
            }
        }
        return cid;
    }

    resolveCourseId();

    function syncEduPlaceField() {
        const mode = $('input[name="classType"]:checked').val();
        if (mode === 'OFFLINE') {
            $('#eduPlaceGroup').show();
            $('#eduPlace').prop('required', true);
        } else {
            $('#eduPlaceGroup').hide();
            $('#eduPlace').prop('required', false);
        }
    }

    function validateEnrollForm() {
        const courseId = resolveCourseId();
        const classType = $('input[name="classType"]:checked').val() || 'ONLINE';
        const eduPlace = $.trim($('#eduPlace').val());

        if (classType === 'OFFLINE' && !eduPlace) {
            alert('오프라인 수강 신청 시 교육장소를 입력하세요.');
            $('#eduPlace').focus();
            return null;
        }
        return {
            courseId: courseId,
            classType: classType,
            eduPlace: classType === 'OFFLINE' ? eduPlace : ''
        };
    }

    $('input[name="classType"]').on('change', syncEduPlaceField);
    syncEduPlaceField();

    $('#courseEnrollForm').on('submit', function(e) {
        const data = validateEnrollForm();
        if (!data) {
            e.preventDefault();
            return false;
        }
        $('#courseId').val(data.courseId);
        if (data.classType !== 'OFFLINE') {
            $('#eduPlace').val('');
        }
    });

    $('#btnAjaxEnroll').on('click', function() {
        const data = validateEnrollForm();
        if (!data) return;

        $.ajax({
            url: ctx + '/user/api/courses/enroll',
            type: 'POST',
            data: data,
            dataType: 'json',
            success: function(res) {
                alert(res.message || '수강신청이 완료되었습니다.');
                if (res.success) {
                    location.href = ctx + '/user/myHistory';
                }
            },
            error: function(xhr) {
                let msg = '수강신청 처리 중 오류가 발생했습니다.';
                if (xhr.responseJSON && xhr.responseJSON.message) {
                    msg = xhr.responseJSON.message;
                }
                alert(msg);
            }
        });
    });
});
</script>
</body>
</html>