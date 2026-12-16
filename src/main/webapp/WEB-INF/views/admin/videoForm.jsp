<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>동영상 ${empty vidSeq ? '등록' : '수정'} - DSEDU ADMIN</title>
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

        .wrap { padding: 24px; max-width: 960px; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 22px; }
        .card h2 { margin: 0 0 18px 0; font-size: 20px; }
        .form-row { margin-bottom: 14px; display: flex; flex-direction: column; gap: 6px; }
        .form-row label { font-size: 13px; font-weight: bold; color: #334155; }
        .form-row input, .form-row select, .form-row textarea {
            padding: 9px 11px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px;
            font-family: inherit; color: #1e293b; background: #fff;
        }
        .url-input-group { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
        .url-input-group input[type="text"] { flex: 1; min-width: 260px; }
        .form-grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        .form-grid-3 { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 14px; }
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

        .preview-box {
            margin-top: 8px; padding: 12px; background: #f8fafc;
            border: 1px solid #e2e8f0; border-radius: 6px;
        }
        .preview-box video { width: 100%; max-height: 320px; background: #000; border-radius: 4px; }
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
                       class="${fn:contains(currentUri, 'video') ? 'active' : ''}">${m.menuNm}</a>
                </li>
            </c:forEach>
        </ul>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">동영상관리 &gt; 동영상 ${empty vidSeq ? '등록' : '수정'}</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <h2>동영상 ${empty vidSeq ? '등록' : '수정'}</h2>
                <form id="videoForm" onsubmit="return false;">
                    <input type="hidden" id="vidSeq" value="${fn:escapeXml(videoDetail.vidSeq)}" />

                    <div class="form-grid-3">
                        <div class="form-row">
                            <label for="vidCd">동영상 코드 *</label>
                            <input type="text" id="vidCd" maxlength="40"
                                   placeholder="예: VID_LEC_01"
                                   value="${fn:escapeXml(videoDetail.vidCd)}" required />
                        </div>
                        <div class="form-row">
                            <label for="vidType">동영상 구분 *</label>
                            <c:set var="curType" value="${empty videoDetail.vidType ? 'LECTURE' : videoDetail.vidType}" />
                            <select id="vidType">
                                <option value="LECTURE" ${curType eq 'LECTURE' ? 'selected' : ''}>강의영상 (LECTURE)</option>
                                <option value="ORIENTATION" ${curType eq 'ORIENTATION' ? 'selected' : ''}>오리엔테이션 (ORIENTATION)</option>
                                <option value="PROMO" ${curType eq 'PROMO' ? 'selected' : ''}>홍보/안내 (PROMO)</option>
                                <option value="ETC" ${curType eq 'ETC' ? 'selected' : ''}>기타 (ETC)</option>
                            </select>
                        </div>
                        <div class="form-row">
                            <label for="useYn">사용여부 *</label>
                            <c:set var="curUseYn" value="${empty videoDetail.useYn ? 'Y' : videoDetail.useYn}" />
                            <select id="useYn">
                                <option value="Y" ${curUseYn eq 'Y' ? 'selected' : ''}>Y</option>
                                <option value="N" ${curUseYn eq 'N' ? 'selected' : ''}>N</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="vidTitle">제목 *</label>
                        <input type="text" id="vidTitle" maxlength="200"
                               placeholder="동영상 제목을 입력하세요"
                               value="${fn:escapeXml(videoDetail.vidTitle)}" required />
                    </div>

                    <div class="form-row">
                        <label for="videoUrl">동영상 URL / 경로 *</label>
                        <div class="url-input-group">
                            <input type="text" id="videoUrl" maxlength="1000"
                                   placeholder="예: https://.../sample.mp4 또는 ${pageContext.request.contextPath}/admin/api/videos/${empty vidSeq ? '1' : vidSeq}/stream"
                                   value="${fn:escapeXml(videoDetail.videoUrl)}" required />
                            <button type="button" id="btnUploadMp4" class="btn btn-secondary">MP4 업로드</button>
                            <input type="file" id="mp4FileInput" accept="video/mp4,.mp4" style="display:none;" />
                        </div>
                    </div>

                    <div class="form-grid-3">
                        <div class="form-row">
                            <label for="thumbUrl">썸네일 URL</label>
                            <input type="text" id="thumbUrl" maxlength="1000"
                                   placeholder="예: https://.../thumb.jpg"
                                   value="${fn:escapeXml(videoDetail.thumbUrl)}" />
                        </div>
                        <div class="form-row">
                            <label for="durationSec">재생시간 (초)</label>
                            <input type="number" id="durationSec" min="0" max="86400"
                                   value="${empty videoDetail.durationSec ? 0 : fn:escapeXml(videoDetail.durationSec)}" />
                        </div>
                        <div class="form-row">
                            <label for="sortOrd">정렬순서</label>
                            <input type="number" id="sortOrd" min="1" max="9999"
                                   value="${empty videoDetail.sortOrd ? 1 : fn:escapeXml(videoDetail.sortOrd)}" />
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="vidDesc">동영상 설명</label>
                        <textarea id="vidDesc" rows="5" maxlength="2000"
                                  placeholder="강의 주제, 학습 목표, 참고 사항 등을 입력하세요."><c:out value="${videoDetail.vidDesc}" /></textarea>
                    </div>

                    <div class="form-row">
                        <label>미리보기</label>
                        <div class="preview-box">
                            <video id="videoPreview" controls preload="metadata"
                                   poster="${fn:escapeXml(videoDetail.thumbUrl)}"
                                   src="${fn:escapeXml(videoDetail.videoUrl)}"></video>
                        </div>
                    </div>

                    <div class="btn-group">
                        <a href="${pageContext.request.contextPath}/admin/videoMng" class="btn btn-secondary">목록으로</a>
                        <button type="button" id="btnSaveVideo" class="btn btn-primary">저장</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const vidSeqVal = ($('#vidSeq').val() || '').trim();

    $('#videoUrl').on('change blur', function() {
        const url = ($(this).val() || '').trim();
        $('#videoPreview').attr('src', url);
    });

    $('#thumbUrl').on('change blur', function() {
        const poster = ($(this).val() || '').trim();
        $('#videoPreview').attr('poster', poster);
    });

    $('#btnUploadMp4').click(function() {
        $('#mp4FileInput').val('').click();
    });

    $('#mp4FileInput').change(function() {
        const file = this.files && this.files[0];
        if (!file) return;

        const formData = new FormData();
        formData.append('file', file);

        $.ajax({
            url: ctx + '/admin/api/videos/upload',
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    const streamUrl = vidSeqVal
                        ? (ctx + '/admin/api/videos/' + encodeURIComponent(vidSeqVal) + '/stream')
                        : (ctx + '/admin/api/videos/stream?file=' + encodeURIComponent(res.storedFileNm));
                    $('#videoUrl').val(streamUrl).trigger('change');
                    alert(res.message || 'MP4 파일이 업로드되었습니다.');
                } else {
                    alert((res && res.message) || 'MP4 업로드에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('MP4 업로드 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    $('#btnSaveVideo').click(function() {
        const vidCd = ($('#vidCd').val() || '').trim();
        const vidTitle = ($('#vidTitle').val() || '').trim();
        const videoUrl = ($('#videoUrl').val() || '').trim();

        if (!vidCd) {
            alert('동영상 코드를 입력하세요.');
            $('#vidCd').focus();
            return;
        }
        if (!vidTitle) {
            alert('동영상 제목을 입력하세요.');
            $('#vidTitle').focus();
            return;
        }
        if (!videoUrl) {
            alert('동영상 URL 또는 경로를 입력하세요.');
            $('#videoUrl').focus();
            return;
        }

        const seqRaw = ($('#vidSeq').val() || '').trim();
        const durationRaw = ($('#durationSec').val() || '').trim();
        const sortOrdRaw = ($('#sortOrd').val() || '').trim();

        const payload = {
            vidSeq: seqRaw === '' ? null : seqRaw,
            vidCd: vidCd,
            vidTitle: vidTitle,
            vidType: $('#vidType').val(),
            videoUrl: videoUrl,
            thumbUrl: ($('#thumbUrl').val() || '').trim(),
            durationSec: durationRaw === '' ? 0 : parseInt(durationRaw, 10),
            sortOrd: sortOrdRaw === '' ? 1 : parseInt(sortOrdRaw, 10),
            useYn: $('#useYn').val(),
            vidDesc: ($('#vidDesc').val() || '').trim()
        };

        $.ajax({
            url: ctx + '/admin/api/videos/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '저장되었습니다.');
                    location.href = ctx + '/admin/videoMng';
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