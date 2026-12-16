<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>CMS 관리 - DSEDU ADMIN</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f1f5f9; color: #0f172a; }

        /* 좌측 메뉴 + 메인 레이아웃 */
        .admin-shell { display: flex; min-height: 100vh; }
        .admin-left {
            width: 220px; background: #0f172a; color: #e2e8f0; padding: 20px 14px;
            flex-shrink: 0; display: flex; flex-direction: column; gap: 6px;
        }
        .admin-left .brand {
            font-size: 18px; font-weight: 800; color: #38bdf8;
            padding: 4px 10px 14px; border-bottom: 1px solid #1e293b; margin-bottom: 8px;
        }
        .admin-left .side-group-label {
            font-size: 11px; color: #94a3b8; font-weight: 700;
            padding: 6px 12px 2px; letter-spacing: 0.4px;
        }
        .admin-left a {
            display: block; padding: 10px 12px; border-radius: 6px;
            color: #cbd5e1; text-decoration: none; font-size: 13px; font-weight: 700;
        }
        .admin-left a:hover { background: #1e293b; color: #fff; }
        .admin-left a.active { background: #0284c7; color: #fff; }
        .admin-main { flex: 1; min-width: 0; }

        .wrap { max-width: 1200px; margin: 0 auto; padding: 24px; }
        .top-bar {
            display: flex; justify-content: space-between; align-items: center;
            gap: 12px; flex-wrap: wrap; margin-bottom: 18px;
        }
        .top-bar h1 { margin: 0; font-size: 20px; font-weight: 800; }
        .grid-layout { display: grid; grid-template-columns: 1.35fr 0.9fr; gap: 18px; align-items: start; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 20px; }
        .card-title { margin: 0 0 14px 0; font-size: 16px; font-weight: 800; }
        .filter-row { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 14px; }
        input, select {
            height: 34px; padding: 0 10px; border: 1px solid #cbd5e1;
            border-radius: 6px; font-size: 13px; color: #0f172a; background: #fff;
        }
        .btn {
            height: 34px; padding: 0 13px; border: none; border-radius: 6px;
            font-size: 12px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center;
        }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-secondary { background: #e2e8f0; color: #1e293b; }
        .btn-sm { height: 26px; padding: 0 9px; font-size: 11px; }
        table { width: 100%; border-collapse: collapse; font-size: 12px; }
        th, td { padding: 9px 10px; border-bottom: 1px solid #e2e8f0; text-align: left; vertical-align: middle; }
        th { background: #f8fafc; color: #475569; font-weight: 700; }
        .badge-on { background: #dcfce7; color: #166534; padding: 2px 7px; border-radius: 4px; font-weight: 700; }
        .badge-off { background: #fee2e2; color: #991b1b; padding: 2px 7px; border-radius: 4px; font-weight: 700; }
        .form-group { margin-bottom: 12px; }
        .form-group label { display: block; font-size: 12px; font-weight: 700; color: #334155; margin-bottom: 4px; }
        .form-group input, .form-group select { width: 100%; }
        .form-two { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        @media (max-width: 960px) {
            .admin-shell { flex-direction: column; }
            .admin-left { width: 100%; }
            .grid-layout { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<div class="admin-shell">
    <!-- 좌측 Left 메뉴 -->
    <aside class="admin-left">
        <div class="brand">DSEDU ADMIN</div>
        <div class="side-group-label">관리 메뉴</div>
        <div id="adminLeftDynamicLinks">
            <a href="${ctx}/admin/contentMng">콘텐츠 관리</a>
            <a href="${ctx}/admin/cms" class="active">CMS 메뉴 관리</a>
        </div>
        <a href="${ctx}/user/main" style="margin-top:auto; border-top:1px solid #1e293b; padding-top:14px;">사용자 메인 보기</a>
    </aside>

    <div class="admin-main">
        <div class="wrap">
            <div class="top-bar">
                <h1>CMS 메뉴 관리</h1>
                <div style="display:flex; gap:8px;">
                    <button type="button" id="btnNewCmsMenu" class="btn btn-primary">+ 신규 메뉴 등록</button>
                    <a href="${ctx}/admin/contentMng" class="btn btn-secondary" style="text-decoration:none;">콘텐츠 관리</a>
                    <a href="${ctx}/user/main" class="btn btn-secondary" style="text-decoration:none;">사용자 메인 보기</a>
                </div>
            </div>

            <div class="grid-layout">
                <!-- 좌측 메뉴 목록 -->
                <div class="card">
                    <h2 class="card-title">등록된 CMS 메뉴</h2>
                    <div class="filter-row">
                        <select id="fltMenuArea">
                            <option value="">전체 영역</option>
                            <option value="TOP">TOP (상단)</option>
                            <option value="SIDE">SIDE (사이드)</option>
                            <option value="QUICK">QUICK (퀵패널)</option>
                        </select>
                        <select id="fltUseYn">
                            <option value="">전체 상태</option>
                            <option value="Y">사용(Y)</option>
                            <option value="N">미사용(N)</option>
                        </select>
                        <input type="text" id="fltKeyword" placeholder="메뉴명/코드/URL 검색" style="flex:1; min-width:150px;" />
                        <button type="button" id="btnSearchCms" class="btn btn-primary">조회</button>
                    </div>

                    <div style="overflow-x:auto;">
                        <table>
                            <thead>
                                <tr>
                                    <th>순서</th>
                                    <th>영역</th>
                                    <th>메뉴명</th>
                                    <th>URL</th>
                                    <th>새창</th>
                                    <th>상태</th>
                                    <th>관리</th>
                                </tr>
                            </thead>
                            <tbody id="cmsListBody">
                                <tr><td colspan="7" style="text-align:center; color:#64748b; padding:24px;">불러오는 중...</td></tr>
                            </tbody>
                        </table>
                    </div>
                </div>

                <!-- 우측 메뉴 등록/수정 폼 -->
                <div class="card">
                    <h2 id="cmsFormHeading" class="card-title">신규 CMS 메뉴 등록</h2>
                    <form id="cmsMenuForm">
                        <input type="hidden" id="menuSeq" name="menuSeq" />

                        <div class="form-two">
                            <div class="form-group">
                                <label for="menuCd">메뉴 코드 *</label>
                                <input type="text" id="menuCd" name="menuCd" placeholder="예: CMS_GUIDE" required />
                            </div>
                            <div class="form-group">
                                <label for="menuArea">노출 영역 *</label>
                                <select id="menuArea" name="menuArea">
                                    <option value="TOP">TOP (상단)</option>
                                    <option value="SIDE">SIDE (사이드)</option>
                                    <option value="QUICK">QUICK (퀵패널)</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="menuNm">메뉴명 *</label>
                            <input type="text" id="menuNm" name="menuNm" placeholder="예: 수강안내" required />
                        </div>

                        <div class="form-group">
                            <label for="menuUrl">이동 URL *</label>
                            <input type="text" id="menuUrl" name="menuUrl" placeholder="예: /user/courseList 또는 /admin/cms" required />
                        </div>

                        <div class="form-two">
                            <div class="form-group">
                                <label for="sortNo">정렬 순서</label>
                                <input type="number" id="sortNo" name="sortNo" value="1" min="1" />
                            </div>
                            <div class="form-group">
                                <label for="targetYn">새 창 여부</label>
                                <select id="targetYn" name="targetYn">
                                    <option value="N">현재 창 (N)</option>
                                    <option value="Y">새 창 (Y)</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="useYn">사용 여부</label>
                            <select id="useYn" name="useYn">
                                <option value="Y">사용 (Y)</option>
                                <option value="N">미사용 (N)</option>
                            </select>
                        </div>

                        <div style="display:flex; gap:8px; justify-content:flex-end; margin-top:14px;">
                            <button type="button" id="btnResetCmsForm" class="btn btn-secondary">초기화</button>
                            <button type="submit" id="btnSaveCmsMenu" class="btn btn-primary">저장</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    const ctx = '${ctx}';

    function esc(s) {
        return $('<div>').text(s == null ? '' : String(s)).html();
    }

    function resolveUrl(rawUrl) {
        const url = String(rawUrl || '').trim();
        if (!url) return '#';
        if (url.startsWith('http://') || url.startsWith('https://')) return url;
        if (url.startsWith('/')) {
            return (ctx && !url.startsWith(ctx + '/')) ? (ctx + url) : url;
        }
        return (ctx ? ctx + '/' : '') + url;
    }

    function isSafeHref(href) {
        const lower = String(href || '').trim().toLowerCase();
        return lower.startsWith('/') || lower.startsWith('http://') || lower.startsWith('https://');
    }

    function loadSideMenus() {
        const currentPath = window.location.pathname;
        $.get(ctx + '/api/cms/menus', { menuArea: 'SIDE' }, function(res) {
            if (!res || !res.success || !Array.isArray(res.menus) || res.menus.length === 0) {
                return;
            }
            const adminMenus = res.menus.filter(function(m) {
                const u = String(m.menuUrl || '');
                return u.indexOf('/admin/') !== -1 || u.indexOf('admin') !== -1;
            });
            if (adminMenus.length === 0) return;

            const html = adminMenus.map(function(m) {
                const href = resolveUrl(m.menuUrl);
                if (!isSafeHref(href)) return '';
                const isActive = href.startsWith('/') && currentPath === href;
                const targetAttr = (m.targetYn === 'Y') ? ' target="_blank" rel="noopener noreferrer"' : '';
                return '<a href="' + esc(href) + '"' + targetAttr + (isActive ? ' class="active"' : '') + '>' + esc(m.menuNm) + '</a>';
            }).filter(Boolean).join('');

            if (html) {
                $('#adminLeftDynamicLinks').html(html);
            }
        }, 'json');
    }

    function resetCmsForm() {
        $('#menuSeq').val('');
        $('#menuCd').val('');
        $('#menuArea').val('TOP');
        $('#menuNm').val('');
        $('#menuUrl').val('');
        $('#sortNo').val(1);
        $('#targetYn').val('N');
        $('#useYn').val('Y');
        $('#cmsFormHeading').text('신규 CMS 메뉴 등록');
    }

    function loadCmsMenus() {
        $.ajax({
            url: ctx + '/admin/api/cms/list',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({
                page: 1,
                rows: 50,
                menuArea: $('#fltMenuArea').val(),
                useYn: $('#fltUseYn').val(),
                keyword: $.trim($('#fltKeyword').val())
            }),
            dataType: 'json',
            success: function(res) {
                const $tbody = $('#cmsListBody');
                if (!res || !res.success || !Array.isArray(res.rows) || res.rows.length === 0) {
                    $tbody.html('<tr><td colspan="7" style="text-align:center; color:#64748b; padding:24px;">등록된 CMS 메뉴가 없습니다.</td></tr>');
                    return;
                }

                const html = res.rows.map(function(r) {
                    const isUse = (r.useYn === 'Y');
                    const nextUse = isUse ? 'N' : 'Y';
                    return '<tr>'
                        + '<td>' + esc(r.sortNo) + '</td>'
                        + '<td><strong>' + esc(r.menuArea) + '</strong></td>'
                        + '<td><strong>' + esc(r.menuNm) + '</strong><br/><span style="color:#64748b; font-size:11px;">' + esc(r.menuCd) + '</span></td>'
                        + '<td style="word-break:break-all;">' + esc(r.menuUrl) + '</td>'
                        + '<td>' + (r.targetYn === 'Y' ? 'Y' : 'N') + '</td>'
                        + '<td><span class="' + (isUse ? 'badge-on' : 'badge-off') + '">' + (isUse ? '사용' : '미사용') + '</span></td>'
                        + '<td style="white-space:nowrap;">'
                        + '<button type="button" class="btn btn-secondary btn-sm btn-edit-cms" data-seq="' + esc(r.menuSeq) + '">수정</button> '
                        + '<button type="button" class="btn btn-secondary btn-sm btn-toggle-cms" data-seq="' + esc(r.menuSeq) + '" data-next="' + nextUse + '">' + (isUse ? '숨김' : '노출') + '</button>'
                        + '</td>'
                        + '</tr>';
                }).join('');
                $tbody.html(html);
            },
            error: function(xhr) {
                console.error('[CMS] 목록 조회 실패:', xhr.status);
                $('#cmsListBody').html('<tr><td colspan="7" style="text-align:center; color:#dc2626; padding:24px;">CMS 목록을 불러오지 못했습니다. (HTTP ' + xhr.status + ')</td></tr>');
            }
        });
    }

    $('#btnNewCmsMenu, #btnResetCmsForm').on('click', resetCmsForm);
    $('#btnSearchCms').on('click', loadCmsMenus);
    $('#fltKeyword').on('keydown', function(e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            loadCmsMenus();
        }
    });

    $(document).on('click', '.btn-edit-cms', function() {
        const seq = $(this).data('seq');
        $.get(ctx + '/admin/api/cms/' + encodeURIComponent(seq), function(res) {
            if (!res || !res.success || !res.data) {
                alert(res && res.message ? res.message : '상세 조회 실패');
                return;
            }
            const d = res.data;
            $('#menuSeq').val(d.menuSeq || '');
            $('#menuCd').val(d.menuCd || '');
            $('#menuArea').val(d.menuArea || 'TOP');
            $('#menuNm').val(d.menuNm || '');
            $('#menuUrl').val(d.menuUrl || '');
            $('#sortNo').val(d.sortNo != null ? d.sortNo : 1);
            $('#targetYn').val(d.targetYn === 'Y' ? 'Y' : 'N');
            $('#useYn').val(d.useYn === 'N' ? 'N' : 'Y');
            $('#cmsFormHeading').text('CMS 메뉴 수정 (#' + d.menuSeq + ')');
        }, 'json');
    });

    $(document).on('click', '.btn-toggle-cms', function() {
        const seq = $(this).data('seq');
        const nextUse = $(this).data('next');
        $.ajax({
            url: ctx + '/admin/api/cms/' + encodeURIComponent(seq) + '/useYn',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({ useYn: nextUse }),
            dataType: 'json',
            success: function(res) {
                alert(res.message || '처리되었습니다.');
                if (res.success) loadCmsMenus();
            }
        });
    });

    $('#cmsMenuForm').on('submit', function(e) {
        e.preventDefault();
        const payload = {
            menuSeq: $('#menuSeq').val() || null,
            menuCd: $.trim($('#menuCd').val()),
            menuArea: $('#menuArea').val(),
            menuNm: $.trim($('#menuNm').val()),
            menuUrl: $.trim($('#menuUrl').val()),
            sortNo: Number($('#sortNo').val() || 1),
            targetYn: $('#targetYn').val(),
            useYn: $('#useYn').val()
        };

        $.ajax({
            url: ctx + '/admin/api/cms/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                alert(res.message || '저장되었습니다.');
                if (res.success) {
                    if (!payload.menuSeq) resetCmsForm();
                    loadCmsMenus();
                }
            }
        });
    });

    loadSideMenus();
    loadCmsMenus();
});
</script>
</body>
</html>