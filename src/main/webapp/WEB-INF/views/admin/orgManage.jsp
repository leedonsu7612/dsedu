<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>조직도 관리 - DSEDU ADMIN</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f1f5f9; color: #0f172a; }

        .admin-shell { display: flex; min-height: 100vh; }
        .admin-left {
            width: 240px; background: #0f172a; color: #e2e8f0; padding: 20px 14px;
            flex-shrink: 0; display: flex; flex-direction: column; gap: 6px;
        }
        .admin-left .brand {
            font-size: 18px; font-weight: 800; color: #38bdf8;
            padding: 4px 10px 14px; border-bottom: 1px solid #1e293b; margin-bottom: 8px;
        }
        .admin-left a {
            display: block; padding: 10px 12px; border-radius: 6px;
            color: #cbd5e1; text-decoration: none; font-size: 13px; font-weight: 700;
        }
        .admin-left a:hover { background: #1e293b; color: #fff; }
        .admin-left a.active { background: #0284c7; color: #fff; }

        .admin-main { flex: 1; min-width: 0; }
        .wrap { max-width: 1280px; margin: 0 auto; padding: 24px; }
        .top-bar {
            display: flex; justify-content: space-between; align-items: center;
            gap: 12px; flex-wrap: wrap; margin-bottom: 18px;
        }
        .top-bar h1 { margin: 0; font-size: 20px; font-weight: 800; }

        .org-layout { display: grid; grid-template-columns: 1.2fr 0.9fr; gap: 18px; align-items: start; }
        .card { background: #fff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 20px; }
        .card-head {
            display: flex; justify-content: space-between; align-items: center;
            gap: 8px; flex-wrap: wrap; margin-bottom: 14px;
        }
        .card-title { margin: 0; font-size: 16px; font-weight: 800; }

        .toolbar { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 14px; }
        input, select {
            height: 34px; padding: 0 10px; border: 1px solid #cbd5e1;
            border-radius: 6px; font-size: 13px; color: #0f172a; background: #fff;
        }
        .btn {
            height: 34px; padding: 0 13px; border: none; border-radius: 6px;
            font-size: 12px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 4px;
        }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-success { background: #059669; color: #fff; }
        .btn-secondary { background: #e2e8f0; color: #1e293b; }
        .btn-sm { height: 26px; padding: 0 8px; font-size: 11px; }

        /* 트리 스타일 */
        .tree-box {
            border: 1px solid #e2e8f0; border-radius: 8px; padding: 12px;
            background: #f8fafc; max-height: 580px; overflow: auto;
        }
        .tree-ul { list-style: none; margin: 0; padding-left: 0; }
        .tree-ul .tree-ul { padding-left: 22px; border-left: 1px dashed #cbd5e1; margin-left: 10px; }
        .tree-node { margin: 4px 0; }
        .tree-row {
            display: flex; align-items: center; justify-content: space-between; gap: 8px;
            padding: 7px 10px; border-radius: 6px; background: #fff; border: 1px solid #e2e8f0;
        }
        .tree-row.selected { background: #eff6ff; border-color: #2563eb; }
        .tree-left { display: flex; align-items: center; gap: 6px; min-width: 0; flex: 1; cursor: pointer; }
        .tree-toggle {
            width: 20px; height: 20px; border: none; background: transparent;
            cursor: pointer; font-weight: 800; color: #475569; padding: 0; flex-shrink: 0;
        }
        .tree-name { font-size: 13px; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .tree-code { font-size: 11px; color: #64748b; }
        .badge-on { background: #dcfce7; color: #166534; padding: 2px 6px; border-radius: 4px; font-size: 11px; font-weight: 700; }
        .badge-off { background: #fee2e2; color: #991b1b; padding: 2px 6px; border-radius: 4px; font-size: 11px; font-weight: 700; }

        .form-group { margin-bottom: 12px; }
        .form-group label { display: block; font-size: 12px; font-weight: 700; color: #334155; margin-bottom: 4px; }
        .form-group input, .form-group select { width: 100%; }
        .form-two { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }

        @media (max-width: 960px) {
            .admin-shell { flex-direction: column; }
            .admin-left { width: 100%; }
            .org-layout { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="currentUri" value="${pageContext.request.requestURI}" />

<div class="admin-shell">
    <aside class="admin-left">
        <div class="brand">DSEDU ADMIN</div>
        <c:choose>
            <c:when test="${not empty ALLOWED_MENUS}">
                <c:forEach var="m" items="${ALLOWED_MENUS}">
                    <a href="${ctx}${m.menuUrl}" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">${m.menuNm}</a>
                </c:forEach>
            </c:when>
            <c:otherwise>
                <a href="${ctx}/admin/cms">CMS 메뉴 관리</a>
                <a href="${ctx}/admin/contentMng">콘텐츠 관리</a>
                <a href="${ctx}/admin/org" class="active">조직도 관리</a>
            </c:otherwise>
        </c:choose>
    </aside>

    <div class="admin-main">
        <div class="wrap">
            <div class="top-bar">
                <h1>조직도 관리</h1>
                <div style="display:flex; gap:8px;">
                    <button type="button" id="btnAddRootDept" class="btn btn-primary">+ 최상위 부서 등록</button>
                    <button type="button" id="btnAddChildDept" class="btn btn-success" disabled>+ 하위 부서 추가</button>
                </div>
            </div>

            <div class="org-layout">
                <!-- 좌측 트리 영역 -->
                <div class="card">
                    <div class="card-head">
                        <h2 class="card-title">조직도</h2>
                        <div style="display:flex; gap:6px;">
                            <button type="button" id="btnExpandAll" class="btn btn-secondary btn-sm">전체 펼치기</button>
                            <button type="button" id="btnCollapseAll" class="btn btn-secondary btn-sm">전체 접기</button>
                        </div>
                    </div>

                    <div class="toolbar">
                        <input type="text" id="orgKeyword" placeholder="부서명 또는 부서코드 검색" style="flex:1; min-width:160px;" />
                        <select id="orgUseYn">
                            <option value="">전체 상태</option>
                            <option value="Y">사용(Y)</option>
                            <option value="N">미사용(N)</option>
                        </select>
                        <button type="button" id="btnSearchOrg" class="btn btn-primary">조회</button>
                    </div>

                    <div id="orgTreeContainer" class="tree-box">
                        <div style="color:#64748b; padding:16px; text-align:center;">조직도를 불러오는 중...</div>
                    </div>
                </div>

                <!-- 우측 부서 등록/수정 폼 -->
                <div class="card">
                    <h2 id="orgFormTitle" class="card-title">부서 정보 등록/수정</h2>
                    <form id="orgDeptForm">
                        <input type="hidden" id="deptSeq" name="deptSeq" />

                        <div class="form-two">
                            <div class="form-group">
                                <label for="deptCd">부서 코드 *</label>
                                <input type="text" id="deptCd" name="deptCd" placeholder="예: DEPT_EDU_01" required />
                            </div>
                            <div class="form-group">
                                <label for="parentDeptCd">상위 부서</label>
                                <select id="parentDeptCd" name="parentDeptCd">
                                    <option value="">(최상위 부서)</option>
                                </select>
                            </div>
                        </div>

                        <div class="form-group">
                            <label for="deptNm">부서명 *</label>
                            <input type="text" id="deptNm" name="deptNm" placeholder="예: 교육운영팀" required />
                        </div>

                        <div class="form-two">
                            <div class="form-group">
                                <label for="leaderNm">부서장</label>
                                <input type="text" id="leaderNm" name="leaderNm" placeholder="예: 홍길동" />
                            </div>
                            <div class="form-group">
                                <label for="sortNo">정렬 순서</label>
                                <input type="number" id="sortNo" name="sortNo" value="1" min="1" />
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
                            <button type="button" id="btnResetOrgForm" class="btn btn-secondary">초기화</button>
                            <button type="submit" id="btnSaveOrgDept" class="btn btn-primary">저장</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
jQuery(function($) {
    const ctx = '${ctx}';
    let flatDepts = [];
    let selectedDeptCd = null;
    const collapsedSet = new Set();

    function esc(v) {
        return $('<div>').text(v == null ? '' : String(v)).html();
    }

    function buildTree(list) {
        const map = new Map();
        const roots = [];

        list.forEach(function(item) {
            map.set(String(item.deptCd), Object.assign({}, item, { children: [] }));
        });

        list.forEach(function(item) {
            const node = map.get(String(item.deptCd));
            const parentKey = item.parentDeptCd ? String(item.parentDeptCd) : '';
            if (parentKey && map.has(parentKey)) {
                map.get(parentKey).children.push(node);
            } else {
                roots.push(node);
            }
        });

        function sortNodes(nodes) {
            nodes.sort(function(a, b) {
                const sa = Number(a.sortNo != null ? a.sortNo : 999);
                const sb = Number(b.sortNo != null ? b.sortNo : 999);
                if (sa !== sb) return sa - sb;
                return String(a.deptNm || '').localeCompare(String(b.deptNm || ''), 'ko');
            });
            nodes.forEach(function(n) {
                if (n.children.length > 0) sortNodes(n.children);
            });
        }

        sortNodes(roots);
        return roots;
    }

    function renderTreeHtml(nodes) {
        if (!nodes || nodes.length === 0) return '';
        return '<ul class="tree-ul">' + nodes.map(function(n) {
            const code = String(n.deptCd || '');
            const hasChildren = Array.isArray(n.children) && n.children.length > 0;
            const isCollapsed = collapsedSet.has(code);
            const isSelected = selectedDeptCd === code;
            const isUse = (n.useYn === 'Y');

            return '<li class="tree-node">'
                + '<div class="tree-row ' + (isSelected ? 'selected' : '') + '" data-cd="' + esc(code) + '">'
                + '<div class="tree-left" data-cd="' + esc(code) + '">'
                + (hasChildren
                    ? '<button type="button" class="tree-toggle" data-cd="' + esc(code) + '">' + (isCollapsed ? '+' : '-') + '</button>'
                    : '<span style="display:inline-block; width:20px; text-align:center; color:#94a3b8;">•</span>')
                + '<span class="tree-name">' + esc(n.deptNm) + '</span>'
                + '<span class="tree-code">(' + esc(code) + ')</span>'
                + (n.leaderNm ? '<span class="tree-code">· ' + esc(n.leaderNm) + '</span>' : '')
                + '</div>'
                + '<span class="' + (isUse ? 'badge-on' : 'badge-off') + '">' + (isUse ? '사용' : '미사용') + '</span>'
                + '</div>'
                + (hasChildren && !isCollapsed ? renderTreeHtml(n.children) : '')
                + '</li>';
        }).join('') + '</ul>';
    }

    function populateParentSelect(excludeDeptCd) {
        const currentVal = $('#parentDeptCd').val();
        const opts = ['<option value="">(최상위 부서)</option>'];
        flatDepts.forEach(function(d) {
            if (excludeDeptCd && String(d.deptCd) === String(excludeDeptCd)) return;
            opts.push('<option value="' + esc(d.deptCd) + '">' + esc(d.deptNm) + ' (' + esc(d.deptCd) + ')</option>');
        });
        $('#parentDeptCd').html(opts.join(''));
        if (currentVal && currentVal !== excludeDeptCd) {
            $('#parentDeptCd').val(currentVal);
        }
    }

    function loadOrgTree() {
        $.ajax({
            url: ctx + '/admin/api/org/tree',
            type: 'GET',
            data: {
                keyword: $.trim($('#orgKeyword').val()),
                useYn: $('#orgUseYn').val()
            },
            dataType: 'json',
            success: function(res) {
                const rows = (res && Array.isArray(res.list)) ? res.list : (Array.isArray(res) ? res : []);
                flatDepts = rows;
                populateParentSelect($('#deptCd').val());

                if (rows.length === 0) {
                    $('#orgTreeContainer').html('<div style="color:#64748b; padding:20px; text-align:center;">등록된 부서가 없습니다.</div>');
                    return;
                }
                const tree = buildTree(rows);
                $('#orgTreeContainer').html(renderTreeHtml(tree));
            },
            error: function(xhr) {
                $('#orgTreeContainer').html('<div style="color:#dc2626; padding:20px; text-align:center;">조직도 조회 실패 (HTTP ' + xhr.status + ')</div>');
            }
        });
    }

    function fillForm(dept, isChildCreate) {
        if (isChildCreate && dept) {
            $('#deptSeq').val('');
            $('#deptCd').val('');
            $('#deptNm').val('');
            $('#leaderNm').val('');
            $('#sortNo').val(1);
            $('#useYn').val('Y');
            populateParentSelect(null);
            $('#parentDeptCd').val(dept.deptCd);
            $('#orgFormTitle').text('하위 부서 등록 (상위: ' + dept.deptNm + ')');
            return;
        }
        if (dept) {
            $('#deptSeq').val(dept.deptSeq || '');
            $('#deptCd').val(dept.deptCd || '');
            $('#deptNm').val(dept.deptNm || '');
            $('#leaderNm').val(dept.leaderNm || '');
            $('#sortNo').val(dept.sortNo != null ? dept.sortNo : 1);
            $('#useYn').val(dept.useYn === 'N' ? 'N' : 'Y');
            populateParentSelect(dept.deptCd);
            $('#parentDeptCd').val(dept.parentDeptCd || '');
            $('#orgFormTitle').text('부서 수정 (' + dept.deptNm + ')');
        } else {
            $('#deptSeq').val('');
            $('#deptCd').val('');
            $('#deptNm').val('');
            $('#leaderNm').val('');
            $('#sortNo').val(1);
            $('#useYn').val('Y');
            populateParentSelect(null);
            $('#parentDeptCd').val('');
            $('#orgFormTitle').text('최상위 부서 등록');
        }
    }

    $(document).on('click', '.tree-toggle', function(e) {
        e.stopPropagation();
        const code = String($(this).data('cd'));
        if (collapsedSet.has(code)) collapsedSet.delete(code);
        else collapsedSet.add(code);
        $('#orgTreeContainer').html(renderTreeHtml(buildTree(flatDepts)));
    });

    $(document).on('click', '.tree-left', function() {
        const code = String($(this).data('cd'));
        const found = flatDepts.find(function(d) { return String(d.deptCd) === code; });
        if (!found) return;
        selectedDeptCd = code;
        $('#btnAddChildDept').prop('disabled', false);
        $('#orgTreeContainer').html(renderTreeHtml(buildTree(flatDepts)));
        fillForm(found, false);
    });

    $('#btnExpandAll').on('click', function() {
        collapsedSet.clear();
        $('#orgTreeContainer').html(renderTreeHtml(buildTree(flatDepts)));
    });

    $('#btnCollapseAll').on('click', function() {
        flatDepts.forEach(function(d) {
            if (d.deptCd) collapsedSet.add(String(d.deptCd));
        });
        $('#orgTreeContainer').html(renderTreeHtml(buildTree(flatDepts)));
    });

    $('#btnAddRootDept, #btnResetOrgForm').on('click', function() {
        fillForm(null, false);
    });

    $('#btnAddChildDept').on('click', function() {
        if (!selectedDeptCd) return;
        const parent = flatDepts.find(function(d) { return String(d.deptCd) === selectedDeptCd; });
        if (parent) fillForm(parent, true);
    });

    $('#btnSearchOrg').on('click', loadOrgTree);
    $('#orgKeyword').on('keydown', function(e) {
        if (e.key === 'Enter') {
            e.preventDefault();
            loadOrgTree();
        }
    });

    $('#orgDeptForm').on('submit', function(e) {
        e.preventDefault();
        const payload = {
            deptSeq: $('#deptSeq').val() || null,
            deptCd: $.trim($('#deptCd').val()),
            parentDeptCd: $('#parentDeptCd').val() || null,
            deptNm: $.trim($('#deptNm').val()),
            leaderNm: $.trim($('#leaderNm').val()),
            sortNo: Number($('#sortNo').val() || 1),
            useYn: $('#useYn').val()
        };

        $.ajax({
            url: ctx + '/admin/api/org/save',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify(payload),
            dataType: 'json',
            success: function(res) {
                alert(res.message || '저장되었습니다.');
                if (res.success) {
                    selectedDeptCd = payload.deptCd;
                    loadOrgTree();
                }
            },
            error: function(xhr) {
                alert('부서 저장 중 오류가 발생했습니다. (HTTP ' + xhr.status + ')');
            }
        });
    });

    loadOrgTree();
});
</script>
</body>
</html>