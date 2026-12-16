<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>온라인 교육 - dsedu</title>
    <style>
        * {
            box-sizing: border-box;
        }
        body {
            font-family: 'Malgun Gothic', 'Apple SD Gothic Neo', sans-serif;
            margin: 0;
            padding: 32px 16px;
            background-color: #f4f6f9;
            color: #1f2937;
        }
        .page-wrap {
            max-width: 920px;
            margin: 0 auto;
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            padding: 28px 32px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }
        .top-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #1e293b;
            padding-bottom: 14px;
            margin-bottom: 22px;
            gap: 12px;
            flex-wrap: wrap;
        }
        .top-bar h1 {
            margin: 0;
            font-size: 22px;
            font-weight: 700;
        }
        .badge-id {
            background-color: #eff6ff;
            color: #1d4ed8;
            border: 1px solid #bfdbfe;
            padding: 4px 10px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 600;
        }
        .course-summary {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 12px 18px;
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px 20px;
            margin-bottom: 24px;
        }
        .summary-item {
            display: flex;
            flex-direction: column;
            gap: 4px;
        }
        .summary-label {
            font-size: 12px;
            color: #64748b;
            font-weight: 600;
        }
        .summary-value {
            font-size: 15px;
            color: #0f172a;
            font-weight: 600;
        }
        .player-card {
            background-color: #0f172a;
            color: #f8fafc;
            border-radius: 10px;
            padding: 36px 24px;
            text-align: center;
            margin-bottom: 24px;
        }
        .player-card h2 {
            margin: 0 0 10px;
            font-size: 20px;
            color: #ffffff;
        }
        .player-card p {
            margin: 0 auto 22px;
            max-width: 600px;
            color: #cbd5e1;
            font-size: 14px;
            line-height: 1.6;
        }
        .progress-box {
            max-width: 520px;
            margin: 0 auto 20px;
            text-align: left;
        }
        .progress-header {
            display: flex;
            justify-content: space-between;
            font-size: 13px;
            color: #e2e8f0;
            margin-bottom: 6px;
        }
        .progress-track {
            width: 100%;
            height: 10px;
            background-color: #334155;
            border-radius: 999px;
            overflow: hidden;
        }
        .progress-fill {
            height: 100%;
            width: 0%;
            background-color: #38bdf8;
            transition: width 0.25s ease;
        }
        .player-controls {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .btn {
            display: inline-block;
            padding: 10px 18px;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            border: 1px solid transparent;
            cursor: pointer;
        }
        .btn-primary {
            background-color: #2563eb;
            color: #ffffff;
        }
        .btn-primary:hover {
            background-color: #1d4ed8;
        }
        .btn-success {
            background-color: #059669;
            color: #ffffff;
        }
        .btn-success:hover {
            background-color: #047857;
        }
        .btn-secondary {
            background-color: #ffffff;
            color: #374151;
            border-color: #d1d5db;
        }
        .btn-secondary:hover {
            background-color: #f9fafb;
        }
        .status-msg {
            margin-top: 14px;
            font-size: 13px;
            color: #7dd3fc;
            min-height: 18px;
        }
        .footer-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            padding-top: 8px;
        }
        .empty-box {
            text-align: center;
            padding: 40px 20px;
            border: 1px dashed #cbd5e1;
            border-radius: 8px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
<div class="page-wrap">
    <div class="top-bar">
        <h1>온라인 교육</h1>
        <c:if test="${not empty course.courseId}">
            <span class="badge-id">과정번호 #${course.courseId}</span>
        </c:if>
    </div>

    <c:choose>
        <c:when test="${not empty course}">
            <div class="course-summary">
                <div class="summary-item">
                    <span class="summary-label">교육분야</span>
                    <span class="summary-value">
                        <c:choose>
                            <c:when test="${not empty course.categoryNm}">${course.categoryNm}</c:when>
                            <c:otherwise>${course.categoryCd}</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <div class="summary-item">
                    <span class="summary-label">과정명</span>
                    <span class="summary-value">${course.courseNm}</span>
                </div>
                <div class="summary-item">
                    <span class="summary-label">교육기간</span>
                    <span class="summary-value">${course.eduPeriod}</span>
                </div>
                <div class="summary-item">
                    <span class="summary-label">수강현황</span>
                    <span class="summary-value">${course.enrollCnt} / ${course.capacity}명</span>
                </div>
            </div>

            <div class="player-card">
                <h2><c:out value="${course.courseNm}"/></h2>
                <p>수업등록이 완료되었습니다. 학습 진도를 체크하거나 학습 완료 버튼을 눌러 수강 이력을 관리하세요.</p>

                <div class="progress-box">
                    <div class="progress-header">
                        <span>현재 학습 진도</span>
                        <span id="progressText">0%</span>
                    </div>
                    <div class="progress-track">
                        <div id="progressBar" class="progress-fill"></div>
                    </div>
                </div>

                <div class="player-controls">
                    <button type="button" id="btnAddProgress" class="btn btn-primary">+20% 진도 반영</button>
                    <button type="button" id="btnCompleteCourse" class="btn btn-success">학습 완료 (100%)</button>
                </div>
                <div id="learnStatusMsg" class="status-msg"></div>
            </div>

            <div class="footer-actions">
                <a href="<c:url value='/user/courseList'/>" class="btn btn-secondary">과정 목록</a>
                <a href="<c:url value='/user/myHistory'/>" class="btn btn-primary">내 수강이력 보기</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-box">
                <p>학습할 과정 정보를 찾을 수 없습니다.</p>
                <a href="<c:url value='/user/courseList'/>" class="btn btn-secondary">과정 목록으로 이동</a>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    (function () {
        let currentProgress = 0;

        const progressBar = document.getElementById("progressBar");
        const progressText = document.getElementById("progressText");
        const statusMsg = document.getElementById("learnStatusMsg");
        const btnAddProgress = document.getElementById("btnAddProgress");
        const btnCompleteCourse = document.getElementById("btnCompleteCourse");

        function renderProgress(rate) {
            const clamped = Math.max(0, Math.min(100, rate));
            currentProgress = clamped;
            if (progressBar) {
                progressBar.style.width = clamped + "%";
            }
            if (progressText) {
                progressText.textContent = clamped + "%";
            }
        }

        if (btnAddProgress) {
            btnAddProgress.addEventListener("click", function () {
                renderProgress(currentProgress + 20);
                if (statusMsg) {
                    statusMsg.textContent = "진도율이 " + currentProgress + "%로 반영되었습니다.";
                }
            });
        }

        if (btnCompleteCourse) {
            btnCompleteCourse.addEventListener("click", function () {
                renderProgress(100);
                if (statusMsg) {
                    statusMsg.textContent = "학습이 완료되었습니다 (100%). 수강이력에서 확인하세요.";
                }
            });
        }

        renderProgress(0);
    })();
</script>
</body>
</html>