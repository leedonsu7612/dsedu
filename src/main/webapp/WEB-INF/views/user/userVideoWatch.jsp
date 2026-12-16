<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title><c:out value="${empty videoDetail.vidTitle ? '동영상 시청' : videoDetail.vidTitle}" /> - DSEDU</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }
        .top-nav {
            height: 56px; background: #0f172a; color: #fff;
            padding: 0 24px; display: flex; align-items: center; justify-content: space-between;
        }
        .brand { font-size: 17px; font-weight: bold; color: #fff; text-decoration: none; }
        .container { max-width: 980px; margin: 0 auto; padding: 24px; }
        .watch-card {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 22px;
        }
        .player-wrap {
            background: #000; border-radius: 6px; overflow: hidden; margin-bottom: 16px;
        }
        .player-wrap video { width: 100%; max-height: 520px; display: block; }

        .progress-bar-box {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px;
            padding: 12px 14px; margin-bottom: 16px;
        }
        .progress-head {
            display: flex; justify-content: space-between; align-items: center;
            gap: 10px; flex-wrap: wrap; font-size: 13px; margin-bottom: 8px;
        }
        .progress-rate-strong {
            font-size: 15px; color: #1d4ed8;
        }
        .badge-complete {
            background: #dcfce7; color: #166534; padding: 2px 8px;
            border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .badge-ing {
            background: #fef3c7; color: #92400e; padding: 2px 8px;
            border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .progress-track {
            width: 100%; height: 8px; background: #e2e8f0; border-radius: 999px; overflow: hidden;
        }
        .progress-fill {
            height: 100%; background: #2563eb; width: 0%; transition: width 0.2s ease;
        }

        .meta-row {
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
            font-size: 13px; color: #64748b; margin-bottom: 10px;
        }
        .type-badge {
            background: #eff6ff; color: #1d4ed8; padding: 3px 9px;
            border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .watch-title { margin: 0 0 12px 0; font-size: 21px; color: #0f172a; }
        .watch-desc {
            margin: 0; padding-top: 14px; border-top: 1px solid #e2e8f0;
            font-size: 14px; line-height: 1.65; color: #334155; white-space: pre-line;
        }
        .action-bar { margin-top: 20px; display: flex; justify-content: space-between; align-items: center; gap: 8px; flex-wrap: wrap; }
        .save-status { font-size: 12px; color: #64748b; }
        .btn {
            height: 36px; padding: 0 16px; border: 1px solid transparent; border-radius: 6px;
            font-size: 13px; font-weight: bold; text-decoration: none; cursor: pointer;
            display: inline-flex; align-items: center; justify-content: center;
        }
        .btn-outline { background: #fff; color: #1d4ed8; border-color: #93c5fd; }
        .btn-outline:hover { background: #eff6ff; }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }
        .empty-state { text-align: center; padding: 48px 16px; color: #64748b; }
    </style>
</head>
<body>
<header class="top-nav">
    <div style="display:flex; align-items:center; gap:20px;">
        <a class="brand" href="${pageContext.request.contextPath}/user/videos">DSEDU</a>
        <nav style="display:flex; align-items:center; gap:14px;">
            <a href="${pageContext.request.contextPath}/user/videos"
               style="color:#fff; font-size:14px; font-weight:bold; text-decoration:none;">
                동영상 시청
            </a>
        </nav>
    </div>
    <div class="user-info">
        <c:if test="${not empty sessionScope.LOGIN_USER}">
            <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
        </c:if>
    </div>
</header>

<main class="container">
    <div class="watch-card">
        <c:choose>
            <c:when test="${notFound}">
                <div class="empty-state">
                    <p>요청하신 동영상을 찾을 수 없거나 현재 이용이 중지된 영상입니다.</p>
                </div>
            </c:when>
            <c:otherwise>
                <c:set var="initPosSec" value="${empty progressInfo.lastPosSec ? 0 : progressInfo.lastPosSec}" />
                <c:set var="initRate" value="${empty progressInfo.progressRate ? 0 : progressInfo.progressRate}" />
                <c:set var="initCompletedYn" value="${empty progressInfo.completedYn ? 'N' : progressInfo.completedYn}" />

                <c:set var="rawVideoUrl" value="${videoDetail.videoUrl}" />
                <c:set var="extractedFile" value="" />
                <c:choose>
                    <c:when test="${fn:contains(rawVideoUrl, 'file=')}">
                        <c:set var="afterFileParam" value="${fn:substringAfter(rawVideoUrl, 'file=')}" />
                        <c:set var="extractedFile" value="${fn:contains(afterFileParam, '&') ? fn:substringBefore(afterFileParam, '&') : afterFileParam}" />
                    </c:when>
                    <c:when test="${not empty rawVideoUrl}">
                        <c:set var="extractedFile" value="${rawVideoUrl}" />
                    </c:when>
                </c:choose>

                <c:choose>
                    <c:when test="${not empty extractedFile}">
                        <c:set var="resolvedUserStreamUrl" value="${pageContext.request.contextPath}/user/api/videos/stream?file=${extractedFile}" />
                    </c:when>
                    <c:otherwise>
                        <c:set var="resolvedUserStreamUrl" value="${fn:replace(rawVideoUrl, '/admin/api/videos/stream', '/user/api/videos/stream')}" />
                    </c:otherwise>
                </c:choose>

                <div class="player-wrap">
                    <video id="watchPlayer" controls preload="metadata"
                           poster="${fn:escapeXml(videoDetail.thumbUrl)}"
                           src="${fn:escapeXml(resolvedUserStreamUrl)}"></video>
                </div>

                <div class="progress-bar-box" aria-label="진도율 확인">
                    <div class="progress-head">
                        <div>
                            <span id="completionBadge" class="${initCompletedYn eq 'Y' ? 'badge-complete' : 'badge-ing'}">
                                ${initCompletedYn eq 'Y' ? '이수 완료' : '수강 중'}
                            </span>
                            <span style="margin-left:8px; color:#334155;">
                                최근 위치: <strong id="lastPosLabel">${initPosSec}초</strong>
                            </span>
                        </div>
                        <div>
                            진도율 확인: <strong id="progressRateLabel" class="progress-rate-strong">${initRate}%</strong>
                        </div>
                    </div>
                    <div class="progress-track">
                        <div id="progressFill" class="progress-fill" style="width: ${initRate}%;"></div>
                    </div>
                </div>

                <div class="meta-row">
                    <span class="type-badge"><c:out value="${videoDetail.vidType}" /></span>
                    <span>코드: <strong><c:out value="${videoDetail.vidCd}" /></strong></span>
                    <span>등록시간: <strong><c:out value="${videoDetail.durationSec}" />초</strong></span>
                    <span>등록일: <c:out value="${videoDetail.regDt}" /></span>
                </div>

                <h1 class="watch-title"><c:out value="${videoDetail.vidTitle}" /></h1>

                <div class="watch-desc"><c:out value="${videoDetail.vidDesc}" /></div>

                <div class="action-bar">
                    <span id="saveStatusText" class="save-status">현재 저장된 진도율: ${initRate}% (${initPosSec}초)</span>
                    <div style="display:flex; gap:8px;">
                        <button type="button" id="btnCheckProgress" class="btn btn-outline">진도율 확인</button>
                        <button type="button" id="btnSaveNow" class="btn btn-primary">진도 저장</button>
                        <a class="btn btn-secondary" href="${pageContext.request.contextPath}/user/videos">목록으로</a>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<c:if test="${not notFound}">
<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const vidSeq = '${fn:escapeXml(videoDetail.vidSeq)}';
    const videoEl = document.getElementById('watchPlayer');

    let savedPosSec = Number('${initPosSec}' || 0);
    let savedRate = Number('${initRate}' || 0);
    let completedYn = '${fn:escapeXml(initCompletedYn)}' || 'N';
    let hasRestoredPos = false;
    let periodicTimer = null;

    function updateUi(posSec, rate, doneYn) {
        const safePos = Math.max(0, Math.floor(Number(posSec || 0)));
        const safeRate = Math.min(100, Math.max(0, Math.floor(Number(rate || 0))));
        const isDone = (doneYn === 'Y');

        $('#lastPosLabel').text(safePos + '초');
        $('#progressRateLabel').text(safeRate + '%');
        $('#progressFill').css('width', safeRate + '%');

        const $badge = $('#completionBadge');
        if (isDone) {
            $badge.removeClass('badge-ing').addClass('badge-complete').text('이수 완료');
        } else {
            $badge.removeClass('badge-complete').addClass('badge-ing').text('수강 중');
        }
    }

    function checkProgress() {
        if (!vidSeq) return;
        $.ajax({
            url: ctx + '/user/api/videos/' + encodeURIComponent(vidSeq) + '/progress',
            type: 'GET',
            dataType: 'json',
            success: function(res) {
                if (res && res.success && res.progress) {
                    savedPosSec = Number(res.progress.lastPosSec || 0);
                    savedRate = Number(res.progress.progressRate || 0);
                    completedYn = res.progress.completedYn || 'N';
                    updateUi(savedPosSec, savedRate, completedYn);
                    $('#saveStatusText').text('진도율 확인 완료: ' + savedRate + '% (위치 ' + savedPosSec + '초)');
                } else {
                    $('#saveStatusText').text(res && res.message ? res.message : '진도율을 불러오지 못했습니다.');
                }
            },
            error: function() {
                $('#saveStatusText').text('진도율 조회 중 오류가 발생했습니다.');
            }
        });
    }

    function sendProgress(forceCompleted) {
        if (!videoEl || !vidSeq) return;

        const currentSec = Math.max(0, Math.floor(videoEl.currentTime || 0));
        const mediaDuration = (videoEl.duration && isFinite(videoEl.duration))
            ? Math.floor(videoEl.duration)
            : Number('${videoDetail.durationSec}' || 0);

        let calcRate = savedRate;
        if (mediaDuration > 0) {
            calcRate = Math.max(savedRate, Math.min(100, Math.round((currentSec * 100) / mediaDuration)));
        }
        const nextCompleted = (forceCompleted || completedYn === 'Y' || calcRate >= 90) ? 'Y' : 'N';
        if (nextCompleted === 'Y' && forceCompleted) {
            calcRate = 100;
        }

        const payload = {
            lastPosSec: currentSec,
            durationSec: mediaDuration,
            progressRate: calcRate,
            completedYn: nextCompleted
        };

        $.ajax({
            url: ctx + '/user/api/videos/' + encodeURIComponent(vidSeq) + '/progress',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success && res.progress) {
                    savedPosSec = Number(res.progress.lastPosSec || currentSec);
                    savedRate = Number(res.progress.progressRate || calcRate);
                    completedYn = res.progress.completedYn || nextCompleted;
                    updateUi(savedPosSec, savedRate, completedYn);
                    $('#saveStatusText').text('진도 저장 완료: ' + savedRate + '% (위치 ' + savedPosSec + '초)');
                }
            }
        });
    }

    videoEl.addEventListener('loadedmetadata', function() {
        if (!hasRestoredPos && savedPosSec > 0) {
            hasRestoredPos = true;
            const maxSeek = (videoEl.duration && isFinite(videoEl.duration))
                ? Math.max(0, videoEl.duration - 1)
                : savedPosSec;
            videoEl.currentTime = Math.min(savedPosSec, maxSeek);
            $('#saveStatusText').text('이전 시청 위치(' + savedPosSec + '초, 진도율 ' + savedRate + '%)에서 이어볼 수 있습니다.');
        }
    });

    videoEl.addEventListener('play', function() {
        if (periodicTimer) clearInterval(periodicTimer);
        periodicTimer = setInterval(function() {
            sendProgress(false);
        }, 10000);
    });

    videoEl.addEventListener('pause', function() {
        if (periodicTimer) {
            clearInterval(periodicTimer);
            periodicTimer = null;
        }
        sendProgress(false);
    });

    videoEl.addEventListener('ended', function() {
        if (periodicTimer) {
            clearInterval(periodicTimer);
            periodicTimer = null;
        }
        sendProgress(true);
    });

    $('#btnCheckProgress').click(function() {
        checkProgress();
    });

    $('#btnSaveNow').click(function() {
        sendProgress(false);
    });

    window.addEventListener('beforeunload', function() {
        if (!videoEl || !vidSeq || videoEl.currentTime <= 0) return;
        const currentSec = Math.max(0, Math.floor(videoEl.currentTime || 0));
        const mediaDuration = (videoEl.duration && isFinite(videoEl.duration))
            ? Math.floor(videoEl.duration)
            : Number('${videoDetail.durationSec}' || 0);
        const calcRate = mediaDuration > 0
            ? Math.max(savedRate, Math.min(100, Math.round((currentSec * 100) / mediaDuration)))
            : savedRate;
        const nextCompleted = (completedYn === 'Y' || calcRate >= 90) ? 'Y' : 'N';

        const blob = new Blob([JSON.stringify({
            lastPosSec: currentSec,
            durationSec: mediaDuration,
            progressRate: calcRate,
            completedYn: nextCompleted
        })], { type: 'application/json; charset=UTF-8' });

        navigator.sendBeacon(ctx + '/user/api/videos/' + encodeURIComponent(vidSeq) + '/progress', blob);
    });
});
</script>

</c:if>
</body>
</html>