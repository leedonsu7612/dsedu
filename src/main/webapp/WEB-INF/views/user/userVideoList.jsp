<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>동영상 학습 - DSEDU</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }
        .top-nav {
            height: 56px; background: #0f172a; color: #fff;
            padding: 0 24px; display: flex; align-items: center; justify-content: space-between;
        }
        .brand { font-size: 17px; font-weight: bold; color: #fff; text-decoration: none; }
        .user-info { font-size: 13px; color: #cbd5e1; }

        .container { max-width: 1120px; margin: 0 auto; padding: 24px; }
        .page-title { margin: 0 0 16px 0; font-size: 22px; color: #0f172a; }

        .filter-bar {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 8px;
            padding: 14px 16px; margin-bottom: 20px;
            display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
        }
        .filter-bar label { font-size: 13px; font-weight: bold; color: #334155; }
        .filter-bar select, .filter-bar input {
            height: 34px; padding: 0 10px; border: 1px solid #cbd5e1;
            border-radius: 6px; font-size: 13px; background: #fff; color: #1e293b;
        }
        .btn {
            height: 34px; padding: 0 14px; border: 1px solid transparent;
            border-radius: 6px; font-size: 13px; font-weight: bold; cursor: pointer;
        }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-secondary { background: #64748b; color: #fff; }
        .btn-secondary:hover { background: #475569; }

        .video-grid {
            display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 18px;
        }
        @media (max-width: 900px) {
            .video-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
        }
        @media (max-width: 600px) {
            .video-grid { grid-template-columns: 1fr; }
        }

        .video-card {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 8px;
            overflow: hidden; display: flex; flex-direction: column;
            cursor: pointer; transition: transform 0.12s ease, box-shadow 0.12s ease;
        }
        .video-card:hover { transform: translateY(-2px); box-shadow: 0 6px 16px rgba(15, 23, 42, 0.08); }
        .thumb-wrap {
            position: relative; background: #0f172a; aspect-ratio: 16 / 9;
            display: flex; align-items: center; justify-content: center; overflow: hidden;
        }
        .thumb-wrap img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .thumb-placeholder { color: #94a3b8; font-size: 13px; font-weight: bold; }
        .duration-badge {
            position: absolute; right: 8px; bottom: 8px;
            background: rgba(15, 23, 42, 0.85); color: #fff;
            padding: 2px 7px; border-radius: 4px; font-size: 12px; font-weight: bold;
        }
        .card-body { padding: 14px; flex: 1; display: flex; flex-direction: column; gap: 6px; }
        .type-tag {
            display: inline-block; align-self: flex-start;
            background: #eff6ff; color: #1d4ed8; border-radius: 4px;
            padding: 2px 8px; font-size: 11px; font-weight: bold;
        }
        .card-title { margin: 0; font-size: 15px; font-weight: bold; color: #0f172a; line-height: 1.4; }
        .card-desc {
            margin: 0; font-size: 13px; color: #475569; line-height: 1.45;
            display: -webkit-box; -webkit-line-clamp: 2; -webkit-box-orient: vertical; overflow: hidden;
        }
        .empty-box {
            grid-column: 1 / -1; background: #fff; border: 1px solid #e2e8f0;
            border-radius: 8px; padding: 40px; text-align: center; color: #64748b; font-size: 14px;
        }

        .pagination {
            margin-top: 22px; display: flex; justify-content: center; align-items: center; gap: 6px; flex-wrap: wrap;
        }
        .page-btn {
            min-width: 34px; height: 34px; padding: 0 10px;
            border: 1px solid #cbd5e1; background: #fff; color: #1e293b;
            border-radius: 6px; font-size: 13px; font-weight: bold; cursor: pointer;
        }
        .page-btn.active { background: #2563eb; color: #fff; border-color: #2563eb; }
        .page-btn:disabled { opacity: 0.45; cursor: default; }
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
    <h1 class="page-title">동영상 학습 목록</h1>

    <div class="filter-bar" id="userVideoFilter">
        <label for="srchVidType">구분:</label>
        <select id="srchVidType">
            <option value="">전체</option>
            <option value="LECTURE" ${vidType eq 'LECTURE' ? 'selected' : ''}>강의영상</option>
            <option value="ORIENTATION" ${vidType eq 'ORIENTATION' ? 'selected' : ''}>오리엔테이션</option>
            <option value="PROMO" ${vidType eq 'PROMO' ? 'selected' : ''}>홍보/안내</option>
            <option value="ETC" ${vidType eq 'ETC' ? 'selected' : ''}>기타</option>
        </select>

        <label for="srchKeyword">검색어:</label>
        <input type="text" id="srchKeyword" value="${fn:escapeXml(keyword)}" placeholder="제목 또는 내용 검색" style="width: 220px;" />

        <button type="button" id="btnSearch" class="btn btn-primary">조회</button>
        <button type="button" id="btnReset" class="btn btn-secondary">초기화</button>
    </div>

    <div id="videoCardGrid" class="video-grid"></div>
    <div id="videoPagination" class="pagination"></div>
</main>

<script>
$(function() {
    const ctx = '${pageContext.request.contextPath}';
    const pageSize = 9;
    let currentPage = 1;

    function formatVidType(code) {
        const map = {
            LECTURE: '강의영상',
            ORIENTATION: '오리엔테이션',
            PROMO: '홍보/안내',
            ETC: '기타'
        };
        return map[code] || code || '기타';
    }

    function formatDuration(sec) {
        const total = Number(sec || 0);
        if (!total || total < 0) return '00:00';
        const m = Math.floor(total / 60);
        const s = total % 60;
        return String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0');
    }

    function escapeHtml(str) {
        return $('<div>').text(str == null ? '' : String(str)).html();
    }

    function renderCards(rows) {
        const $grid = $('#videoCardGrid');
        $grid.empty();

        if (!rows || !rows.length) {
            $grid.append('<div class="empty-box">조회된 동영상이 없습니다.</div>');
            return;
        }

        rows.forEach(function(item) {
            const watchUrl = ctx + '/user/videos/' + encodeURIComponent(item.vidSeq);
            const title = escapeHtml(item.vidTitle);
            const desc = escapeHtml(item.vidDesc || '');
            const typeLabel = escapeHtml(formatVidType(item.vidType));
            const durText = formatDuration(item.durationSec);

            const thumbHtml = item.thumbUrl
                ? '<img src="' + escapeHtml(item.thumbUrl) + '" alt="' + title + '" />'
                : '<span class="thumb-placeholder">VIDEO</span>';

            const cardHtml =
                '<article class="video-card" data-url="' + watchUrl + '">' +
                    '<div class="thumb-wrap">' +
                        thumbHtml +
                        '<span class="duration-badge">' + durText + '</span>' +
                    '</div>' +
                    '<div class="card-body">' +
                        '<span class="type-tag">' + typeLabel + '</span>' +
                        '<h2 class="card-title">' + title + '</h2>' +
                        '<p class="card-desc">' + desc + '</p>' +
                    '</div>' +
                '</article>';
            $grid.append(cardHtml);
        });
    }

    function renderPagination(page, totalPages) {
        const $pager = $('#videoPagination');
        $pager.empty();
        if (!totalPages || totalPages <= 1) return;

        const $prev = $('<button type="button" class="page-btn">이전</button>');
        $prev.prop('disabled', page <= 1);
        $prev.click(function() { loadVideos(page - 1); });
        $pager.append($prev);

        for (let p = 1; p <= totalPages; p++) {
            const $btn = $('<button type="button" class="page-btn"></button>').text(p);
            if (p === page) $btn.addClass('active');
            (function(targetPage) {
                $btn.click(function() { loadVideos(targetPage); });
            })(p);
            $pager.append($btn);
        }

        const $next = $('<button type="button" class="page-btn">다음</button>');
        $next.prop('disabled', page >= totalPages);
        $next.click(function() { loadVideos(page + 1); });
        $pager.append($next);
    }

    function loadVideos(page) {
        currentPage = page || 1;
        const payload = {
            page: currentPage,
            rows: pageSize,
            vidType: $('#srchVidType').val() || '',
            keyword: ($('#srchKeyword').val() || '').trim()
        };

        $.ajax({
            url: ctx + '/user/api/videos/list',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                if (res && res.success) {
                    renderCards(res.rows || []);
                    renderPagination(res.page || 1, res.total || 0);
                } else {
                    renderCards([]);
                    renderPagination(1, 0);
                    alert((res && res.message) || '동영상 목록을 불러오지 못했습니다.');
                }
            },
            error: function(xhr) {
                alert('목록 조회 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    }

    $(document).on('click', '.video-card', function() {
        const url = $(this).data('url');
        if (url) location.href = url;
    });

    $('#btnSearch').click(function() {
        loadVideos(1);
    });

    $('#btnReset').click(function() {
        $('#srchVidType').val('');
        $('#srchKeyword').val('');
        loadVideos(1);
    });

    $('#srchKeyword').keydown(function(e) {
        if (e.keyCode === 13) {
            e.preventDefault();
            loadVideos(1);
        }
    });

    loadVideos(1);
});
</script>
</body>
</html>