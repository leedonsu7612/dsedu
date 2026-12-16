<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>콘텐츠 ${empty cntSeq ? '등록' : '수정'} - DSEDU ADMIN</title>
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
        .btn-danger { background: #dc2626; color: #fff; }
        .btn-danger:hover { background: #b91c1c; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }

        .attach-box { margin-top: 18px; padding-top: 16px; border-top: 1px solid #e2e8f0; }
        .attach-toolbar { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; margin-bottom: 8px; }
        .attach-list { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 6px; }
        .attach-item {
            display: flex; align-items: center; justify-content: space-between;
            padding: 8px 12px; background: #f8fafc; border: 1px solid #e2e8f0;
            border-radius: 6px; font-size: 13px;
        }
        .attach-link { color: #2563eb; font-weight: bold; text-decoration: none; }
        .attach-link:hover { text-decoration: underline; }
        .attach-size { color: #64748b; margin-left: 8px; }
        .attach-notice {
            padding: 10px 12px; background: #f8fafc; border: 1px dashed #cbd5e1;
            border-radius: 6px; font-size: 13px; color: #64748b;
        }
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
                       class="${fn:contains(currentUri, 'content') ? 'active' : ''}">${m.menuNm}</a>
                </li>
            </c:forEach>
        </ul>
        <div class="sidebar-footer">
            <a href="${pageContext.request.contextPath}/auth/logout">로그아웃</a>
        </div>
    </aside>

    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">콘텐츠관리 &gt; 콘텐츠 ${empty cntSeq ? '등록' : '수정'}</div>
            <div class="top-bar-user">
                <c:if test="${not empty sessionScope.LOGIN_USER}">
                    <strong>${sessionScope.LOGIN_USER.userNm}</strong> (${sessionScope.LOGIN_USER.userId})
                </c:if>
            </div>
        </header>

        <div class="wrap">
            <div class="card">
                <h2>콘텐츠 ${empty cntSeq ? '등록' : '수정'}</h2>
                <form id="contentForm" onsubmit="return false;">
                    <input type="hidden" id="cntSeq" value="${fn:escapeXml(contentDetail.cntSeq)}" />

                    <div class="form-grid-3">
                        <div class="form-row">
                            <label for="cntCd">콘텐츠 코드 *</label>
                            <input type="text" id="cntCd" maxlength="40"
                                   placeholder="예: CNT_GUIDE_01"
                                   value="${fn:escapeXml(contentDetail.cntCd)}" required />
                        </div>
                        <div class="form-row">
                            <label for="cntType">콘텐츠 구분 *</label>
                            <c:set var="curType" value="${empty contentDetail.cntType ? 'NOTICE' : contentDetail.cntType}" />
                            <select id="cntType">
                                <option value="NOTICE" ${curType eq 'NOTICE' ? 'selected' : ''}>공지/안내 (NOTICE)</option>
                                <option value="GUIDE" ${curType eq 'GUIDE' ? 'selected' : ''}>이용가이드 (GUIDE)</option>
                                <option value="FAQ" ${curType eq 'FAQ' ? 'selected' : ''}>자주묻는질문 (FAQ)</option>
                                <option value="BANNER" ${curType eq 'BANNER' ? 'selected' : ''}>배너/홍보 (BANNER)</option>
                                <option value="ETC" ${curType eq 'ETC' ? 'selected' : ''}>기타 (ETC)</option>
                            </select>
                        </div>
                        <div class="form-row">
                            <label for="sortOrd">정렬순서</label>
                            <input type="number" id="sortOrd" min="1" max="9999"
                                   value="${empty contentDetail.sortOrd ? 1 : fn:escapeXml(contentDetail.sortOrd)}" />
                        </div>
                    </div>

                    <div class="form-grid-2">
                        <div class="form-row">
                            <label for="cntTitle">제목 *</label>
                            <input type="text" id="cntTitle" maxlength="200"
                                   placeholder="콘텐츠 제목을 입력하세요"
                                   value="${fn:escapeXml(contentDetail.cntTitle)}" required />
                        </div>
                        <div class="form-row">
                            <label for="useYn">사용여부 *</label>
                            <c:set var="curUseYn" value="${empty contentDetail.useYn ? 'Y' : contentDetail.useYn}" />
                            <select id="useYn">
                                <option value="Y" ${curUseYn eq 'Y' ? 'selected' : ''}>Y</option>
                                <option value="N" ${curUseYn eq 'N' ? 'selected' : ''}>N</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-row">
                        <label for="summary">요약</label>
                        <input type="text" id="summary" maxlength="500"
                               placeholder="목록 또는 미리보기에 표시할 요약 문구"
                               value="${fn:escapeXml(contentDetail.summary)}" />
                    </div>

                    <div class="form-row">
                        <label for="cntBody">본문 내용</label>
                        <textarea id="cntBody" rows="10"
                                  placeholder="콘텐츠 본문 내용을 입력하세요."><c:out value="${contentDetail.cntBody}" /></textarea>
                    </div>

                    <div class="form-row attach-box">
                        <label>첨부파일</label>
                        <c:choose>
                            <c:when test="${not empty cntSeq}">
                                <div class="attach-toolbar">
                                    <input type="file" id="attachFileInput" multiple />
                                    <button type="button" id="btnUploadFiles" class="btn btn-primary" style="height:32px; padding:0 12px;">파일 등록</button>
                                </div>
                                <ul id="attachFileList" class="attach-list">
                                    <c:forEach var="f" items="${contentFiles}">
                                        <li class="attach-item" data-file-seq="${f.fileSeq}">
                                            <div>
                                                <a class="attach-link"
                                                   href="${pageContext.request.contextPath}/admin/api/contents/files/${f.fileSeq}/download">
                                                    <c:out value="${f.orgFileNm}" />
                                                </a>
                                                <span class="attach-size">(${f.fileSize} bytes)</span>
                                            </div>
                                            <button type="button" class="btn btn-danger btn-del-file"
                                                    data-file-seq="${f.fileSeq}"
                                                    style="height:28px; padding:0 10px; font-size:12px;">삭제</button>
                                        </li>
                                    </c:forEach>
                                </ul>
                            </c:when>
                            <c:otherwise>
                                <div class="attach-notice">
                                    콘텐츠를 먼저 저장한 뒤 수정 화면에서 첨부파일을 등록할 수 있습니다.
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="btn-group">
                        <a href="${pageContext.request.contextPath}/admin/contentMng" class="btn btn-secondary">목록으로</a>
                        <button type="button" id="btnSaveContent" class="btn btn-primary">저장</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const cntSeqVal = ($('#cntSeq').val() || '').trim();

    function formatBytes(bytes) {
        const n = Number(bytes || 0);
        if (!n) return '0 B';
        if (n < 1024) return n + ' B';
        if (n < 1024 * 1024) return (n / 1024).toFixed(1) + ' KB';
        return (n / (1024 * 1024)).toFixed(1) + ' MB';
    }

    function renderFileList(files) {
        const $list = $('#attachFileList');
        if (!$list.length) return;
        $list.empty();

        if (!files || !files.length) {
            $list.append('<li style="color:#64748b; font-size:13px;">등록된 첨부파일이 없습니다.</li>');
            return;
        }

        files.forEach(function(f) {
            const downloadUrl = ctx + '/admin/api/contents/files/' + encodeURIComponent(f.fileSeq) + '/download';
            const safeName = $('<div>').text(f.orgFileNm || '').html();
            const sizeText = formatBytes(f.fileSize);
            const itemHtml =
                '<li class="attach-item" data-file-seq="' + f.fileSeq + '">' +
                    '<div>' +
                        '<a class="attach-link" href="' + downloadUrl + '">' + safeName + '</a>' +
                        '<span class="attach-size">(' + sizeText + ')</span>' +
                    '</div>' +
                    '<button type="button" class="btn btn-danger btn-del-file" data-file-seq="' + f.fileSeq + '" style="height:28px; padding:0 10px; font-size:12px;">삭제</button>' +
                '</li>';
            $list.append(itemHtml);
        });
    }

    $('#btnSaveContent').click(function() {
        const cntCd = ($('#cntCd').val() || '').trim();
        const cntTitle = ($('#cntTitle').val() || '').trim();

        if (!cntCd) {
            alert('콘텐츠 코드를 입력하세요.');
            $('#cntCd').focus();
            return;
        }
        if (!cntTitle) {
            alert('콘텐츠 제목을 입력하세요.');
            $('#cntTitle').focus();
            return;
        }

        const seqRaw = ($('#cntSeq').val() || '').trim();
        const sortOrdRaw = ($('#sortOrd').val() || '').trim();

        const payload = {
            cntSeq: seqRaw === '' ? null : seqRaw,
            cntCd: cntCd,
            cntType: $('#cntType').val(),
            cntTitle: cntTitle,
            summary: ($('#summary').val() || '').trim(),
            cntBody: $('#cntBody').val() || '',
            sortOrd: sortOrdRaw === '' ? 1 : parseInt(sortOrdRaw, 10),
            useYn: $('#useYn').val()
        };

        $.ajax({
            url: ctx + '/admin/api/contents/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '저장되었습니다.');
                    location.href = ctx + '/admin/contentMng';
                } else {
                    alert((res && res.message) || '저장에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('저장 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    $('#btnUploadFiles').click(function() {
        if (!cntSeqVal) {
            alert('먼저 콘텐츠를 저장하세요.');
            return;
        }
        const inputEl = document.getElementById('attachFileInput');
        if (!inputEl || !inputEl.files || inputEl.files.length === 0) {
            alert('업로드할 파일을 선택하세요.');
            return;
        }

        const formData = new FormData();
        for (let i = 0; i < inputEl.files.length; i++) {
            formData.append('files', inputEl.files[i]);
        }

        $.ajax({
            url: ctx + '/admin/api/contents/' + encodeURIComponent(cntSeqVal) + '/files',
            type: 'POST',
            data: formData,
            processData: false,
            contentType: false,
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '첨부파일이 등록되었습니다.');
                    $('#attachFileInput').val('');
                    renderFileList(res.files || []);
                } else {
                    alert((res && res.message) || '첨부파일 등록에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('첨부파일 업로드 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    $(document).on('click', '.btn-del-file', function() {
        const fileSeq = $(this).data('file-seq');
        if (!fileSeq) return;
        if (!confirm('선택한 첨부파일을 삭제하시겠습니까?')) return;

        $.ajax({
            url: ctx + '/admin/api/contents/files/' + encodeURIComponent(fileSeq) + '/delete',
            type: 'POST',
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    alert(res.message || '삭제되었습니다.');
                    $('li[data-file-seq="' + fileSeq + '"]').remove();
                } else {
                    alert((res && res.message) || '삭제에 실패했습니다.');
                }
            },
            error: function(xhr) {
                alert('첨부파일 삭제 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });
});
</script>
</body>
</html>