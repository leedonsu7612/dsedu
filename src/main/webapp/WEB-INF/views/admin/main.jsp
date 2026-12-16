<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <title>관리자 메인 - dsedu</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/jqueryui/1.13.2/themes/base/jquery-ui.min.css"/>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/css/ui.jqgrid.min.css"/>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/free-jqgrid/4.15.5/jquery.jqgrid.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }

        .layout-wrapper { display: flex; min-height: 100vh; }

        /* 좌측 사이드바 메뉴 */
        .left-sidebar {
            width: 240px;
            background: #1e293b;
            color: #fff;
            position: fixed;
            top: 0;
            left: 0;
            bottom: 0;
            display: flex;
            flex-direction: column;
            z-index: 100;
        }
        .sidebar-brand {
            padding: 18px 20px;
            font-size: 17px;
            font-weight: bold;
            background: #0f172a;
            border-bottom: 1px solid #334155;
            letter-spacing: 0.5px;
        }
        .sidebar-menu {
            list-style: none;
            margin: 0;
            padding: 12px 10px;
            flex: 1;
            overflow-y: auto;
        }
        .sidebar-menu li { margin-bottom: 4px; }
        .sidebar-menu a {
            display: block;
            padding: 11px 14px;
            color: #cbd5e1;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
            border-radius: 6px;
            transition: background 0.15s, color 0.15s;
        }
        .sidebar-menu a:hover { background: #334155; color: #fff; }
        .sidebar-menu a.active { background: #2563eb; color: #fff; }
        .sidebar-footer {
            padding: 14px 16px;
            border-top: 1px solid #334155;
        }
        .sidebar-footer a {
            display: block;
            text-align: center;
            padding: 8px 12px;
            background: #ef4444;
            color: #fff;
            text-decoration: none;
            border-radius: 6px;
            font-size: 13px;
            font-weight: bold;
        }
        .sidebar-footer a:hover { background: #dc2626; }

        /* 우측 메인 영역 */
        .main-content {
            flex: 1;
            margin-left: 240px;
            display: flex;
            flex-direction: column;
            min-width: 0;
        }
        .top-bar {
            min-height: 56px;
            background: #fff;
            border-bottom: 1px solid #e2e8f0;
            padding: 8px 24px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            flex-wrap: wrap;
        }
        .top-bar-title { font-size: 16px; font-weight: bold; color: #0f172a; }
        .top-bar-actions { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
        .top-bar-user { font-size: 13px; color: #475569; }
        .admin-session-bar { display: inline-flex; align-items: center; gap: 6px; flex-wrap: wrap; }

        .wrap { padding: 24px; display: grid; grid-template-columns: 1.6fr 1fr; gap: 20px; }
        .panel { background: #fff; padding: 20px; border-radius: 8px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); min-width: 0; }
        .panel-full { grid-column: 1 / -1; }

        .welcome-box { display: flex; justify-content: space-between; align-items: center; gap: 16px; flex-wrap: wrap; }
        .welcome-box h2 { margin: 0 0 6px; font-size: 19px; color: #0f172a; }
        .welcome-box p { margin: 0; font-size: 13px; color: #475569; }

        .session-box { margin-top: 14px; padding-top: 14px; border-top: 1px solid #e2e8f0; }
        .session-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; gap: 10px; }
        .session-head strong { font-size: 14px; color: #0f172a; }
        .session-badge { padding: 3px 10px; border-radius: 999px; font-size: 12px; font-weight: bold; }
        .session-badge.active { background: #dcfce7; color: #166534; }
        .session-badge.empty { background: #fee2e2; color: #991b1b; }
        .session-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 8px; font-size: 13px; color: #334155; }
        .session-item { background: #f8fafc; padding: 8px 12px; border-radius: 6px; border: 1px solid #e2e8f0; word-break: break-all; }

        .search-bar { display: flex; gap: 8px; margin-bottom: 12px; flex-wrap: wrap; }
        .search-bar select, .search-bar input { padding: 7px 10px; border: 1px solid #cbd5e1; border-radius: 4px; font-family: 'Malgun Gothic', sans-serif; }
        .form-row { margin-bottom: 12px; }
        .form-row label { display: block; font-size: 13px; font-weight: bold; margin-bottom: 4px; color: #334155; }
        .form-row input, .form-row select, .form-row textarea {
            width: 100%;
            padding: 8px;
            box-sizing: border-box;
            border: 1px solid #cbd5e1;
            border-radius: 4px;
            font-family: 'Malgun Gothic', sans-serif;
        }
        .inst-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 12px; }
        .inst-grid .full-col { grid-column: 1 / -1; }

        .btn-group { display: flex; gap: 8px; margin-top: 16px; align-items: center; flex-wrap: wrap; }
        .btn { padding: 9px 14px; border: none; border-radius: 4px; cursor: pointer; font-weight: bold; color: #fff; font-family: 'Malgun Gothic', sans-serif; text-decoration: none; display: inline-block; font-size: 13px; }
        .btn-sm { padding: 5px 10px; font-size: 12px; border-radius: 5px; }
        .btn-new { background: #64748b; }
        .btn-new:hover { background: #475569; }
        .btn-save { background: #2563eb; }
        .btn-save:hover { background: #1d4ed8; }
        .btn-del { background: #dc2626; }
        .btn-del:hover { background: #b91c1c; }
        .btn-inst { background: #059669; }
        .btn-inst:hover { background: #047857; }
        .btn-dark { background: #0f172a; }
        .btn-dark:hover { background: #334155; }

        .alert-ok { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 10px 14px; border-radius: 6px; margin-bottom: 14px; font-size: 13px; font-weight: bold; }
        .alert-err { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; padding: 10px 14px; border-radius: 6px; margin-bottom: 14px; font-size: 13px; font-weight: bold; }
    </style>
</head>
<body>
<c:set var="currentUri" value="${pageContext.request.requestURI}" />
<c:set var="displayName" value="${not empty userNm ? userNm : (not empty sessionScope.LOGIN_USER.userNm ? sessionScope.LOGIN_USER.userNm : '시스템관리자')}" />
<c:set var="displayId" value="${not empty userId ? userId : (not empty sessionScope.LOGIN_USER.userId ? sessionScope.LOGIN_USER.userId : 'admin')}" />
<c:set var="hasLoginUser" value="${not empty sessionScope.LOGIN_USER or not empty loginUser}" />

<div class="layout-wrapper">
    <!-- 좌측 사이드바 메뉴 -->
    <aside class="left-sidebar">
        <div class="sidebar-brand">DSEDU ADMIN</div>
        <ul class="sidebar-menu">
            <c:choose>
                <c:when test="${not empty ALLOWED_MENUS}">
                    <c:forEach var="m" items="${ALLOWED_MENUS}">
                        <li>
                            <a href="<c:url value='${m.menuUrl}'/>" class="${fn:contains(currentUri, m.menuUrl) ? 'active' : ''}">
                                <c:out value="${m.menuNm}"/>
                            </a>
                        </li>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <li><a href="<c:url value='/admin/main'/>" class="${fn:contains(currentUri, '/admin/main') ? 'active' : ''}">관리자 메인</a></li>
                    <li><a href="<c:url value='/admin/instructors'/>" class="${fn:contains(currentUri, '/admin/instructors') ? 'active' : ''}">강사 관리 / 등록</a></li>
                </c:otherwise>
            </c:choose>
        </ul>
        <div class="sidebar-footer">
            <a href="<c:url value='/auth/logout'/>">로그아웃</a>
        </div>
    </aside>

    <!-- 우측 메인 영역 -->
    <div class="main-content">
        <header class="top-bar">
            <div class="top-bar-title">관리자 메인 및 회원·강사 관리</div>
            <div class="top-bar-actions">
                <a href="<c:url value='/admin/instructors'/>" class="btn btn-sm btn-dark">강사 관리 / 등록</a>
                <div class="top-bar-user admin-session-bar">
                    <span id="adminBadgeText">
                        <strong><c:out value="${displayName}"/></strong> (<c:out value="${displayId}"/>)
                    </span>
                    <button type="button" class="btn btn-sm btn-inst" id="btnCreateAdminSession">세션 생성</button>
                    <button type="button" class="btn btn-sm btn-del" id="btnClearAdminSession">세션 초기화</button>
                </div>
            </div>
        </header>

        <div class="wrap">
            <!-- 상단 전체 패널: 환영 및 현재 세션 상태 -->
            <div class="panel panel-full">
                <div class="welcome-box">
                    <div>
                        <h2><c:out value="${displayName}"/> (<c:out value="${displayId}"/>)님, 환영합니다.</h2>
                        <p>세션 상태를 확인하고, 회원 계정 관리와 강사 등록을 바로 처리할 수 있습니다.</p>
                    </div>
                    <div style="display:flex; gap:8px; flex-wrap:wrap;">
                        <button type="button" class="btn btn-sm btn-inst" id="btnCreateAdminSessionCard">시스템관리자(admin) 세션 생성</button>
                        <button type="button" class="btn btn-sm btn-del" id="btnClearAdminSessionCard">세션 초기화</button>
                    </div>
                </div>

                <div class="session-box" id="sessionInfoBox">
                    <div class="session-head">
                        <strong>현재 세션 정보</strong>
                        <span id="sessionStatusBadge" class="session-badge ${hasLoginUser ? 'active' : 'empty'}">
                            ${hasLoginUser ? '세션 활성 (LOGIN_USER 있음)' : '세션 없음'}
                        </span>
                    </div>
                    <div class="session-grid">
                        <div class="session-item">
                            <strong>Session ID:</strong>
                            <span id="viewSessionId"><c:out value="${pageContext.session.id}"/></span>
                        </div>
                        <div class="session-item">
                            <strong>LOGIN_USER:</strong>
                            <span id="viewLoginUser">
                                <c:choose>
                                    <c:when test="${not empty sessionScope.LOGIN_USER}">
                                        <c:out value="${sessionScope.LOGIN_USER}"/>
                                    </c:when>
                                    <c:when test="${not empty loginUser}">
                                        <c:out value="${loginUser}"/>
                                    </c:when>
                                    <c:otherwise>없음</c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                        <div class="session-item">
                            <strong>유지시간(초):</strong>
                            <span id="viewMaxInterval"><c:out value="${pageContext.session.maxInactiveInterval}"/></span>초
                        </div>
                    </div>
                </div>
            </div>

            <!-- 좌측 패널: 관리자 / 사용자 목록 -->
            <div class="panel">
                <h3 style="margin-top:0;">관리자 / 사용자 목록</h3>
                <div class="search-bar">
                    <select id="searchRole">
                        <option value="">전체 권한</option>
                        <option value="ADMIN" selected>관리자 (ADMIN)</option>
                        <option value="USER">일반사용자 (USER)</option>
                    </select>
                    <input type="text" id="keyword" placeholder="아이디 또는 성명 검색" style="width:200px;" />
                    <button type="button" class="btn btn-save" id="btnSearch">조회</button>
                </div>
                <table id="userGrid"></table>
                <div id="userPager"></div>
            </div>

            <!-- 우측 패널: 계정 등록 / 수정 / 삭제 폼 -->
            <div class="panel">
                <h3 style="margin-top:0;" id="formTitle">계정 신규 등록</h3>
                <input type="hidden" id="editMode" value="INSERT" />

                <div class="form-row">
                    <label>아이디 *</label>
                    <input type="text" id="userId" placeholder="영문/숫자 아이디" />
                </div>
                <div class="form-row">
                    <label>비밀번호 <span id="pwHint" style="font-weight:normal; color:#64748b;">(AES-256 암호화 저장)</span></label>
                    <input type="password" id="userPw" placeholder="비밀번호 입력" />
                </div>
                <div class="form-row">
                    <label>성명 *</label>
                    <input type="text" id="userNm" placeholder="성명 입력" />
                </div>
                <div class="form-row">
                    <label>이메일 (AES-256 암호화)</label>
                    <input type="text" id="email" placeholder="example@dsedu.com" />
                </div>
                <div class="form-row">
                    <label>연락처 (AES-256 암호화)</label>
                    <input type="text" id="phone" placeholder="010-0000-0000" />
                </div>
                <div class="form-row">
                    <label>권한 구분</label>
                    <select id="roleCd">
                        <option value="ADMIN">관리자 (ADMIN)</option>
                        <option value="USER">일반사용자 (USER)</option>
                    </select>
                </div>
                <div class="form-row">
                    <label>사용 여부</label>
                    <select id="useYn">
                        <option value="Y">사용 (Y)</option>
                        <option value="N">미사용 (N)</option>
                    </select>
                </div>

                <div class="btn-group">
                    <button type="button" class="btn btn-new" id="btnReset">신규 초기화</button>
                    <button type="button" class="btn btn-save" id="btnSave">저장</button>
                    <button type="button" class="btn btn-del" id="btnDelete" style="display:none;">삭제</button>
                </div>
            </div>

            <!-- 하단 전체 패널: 강사 등록 -->
            <div class="panel panel-full" id="instructorRegisterPanel">
                <div style="display:flex; justify-content:space-between; align-items:center; gap:12px; margin-bottom:12px; flex-wrap:wrap;">
                    <h3 style="margin:0;">강사 등록</h3>
                    <a href="<c:url value='/admin/instructors'/>" class="btn btn-new">강사 전체 목록 보기</a>
                </div>

                <c:if test="${not empty successMsg}">
                    <div class="alert-ok"><c:out value="${successMsg}"/></div>
                </c:if>
                <c:if test="${not empty errorMsg}">
                    <div class="alert-err"><c:out value="${errorMsg}"/></div>
                </c:if>

                <form action="<c:url value='/admin/instructors'/>" method="post" id="instructorForm">
                    <input type="hidden" name="returnUrl" value="/admin/main" />
                    <div class="inst-grid">
                        <div class="form-row">
                            <label for="instNm">강사명 *</label>
                            <input type="text" id="instNm" name="instructorNm" required placeholder="강사명 입력" />
                        </div>
                        <div class="form-row">
                            <label for="instSpecialtyCd">전문분야</label>
                            <select id="instSpecialtyCd" name="specialtyCd">
                                <option value="">선택 안 함</option>
                                <option value="SW">SW개발</option>
                                <option value="SEC">정보보안</option>
                                <option value="AI">인공지능</option>
                            </select>
                        </div>
                        <div class="form-row">
                            <label for="instPhoneNo">연락처</label>
                            <input type="text" id="instPhoneNo" name="phoneNo" placeholder="010-0000-0000" />
                        </div>
                        <div class="form-row">
                            <label for="instEmail">이메일</label>
                            <input type="text" id="instEmail" name="email" placeholder="instructor@dsedu.com" />
                        </div>
                        <div class="form-row">
                            <label for="instUseYn">활동상태</label>
                            <select id="instUseYn" name="useYn">
                                <option value="Y">활동중 (Y)</option>
                                <option value="N">미활동 (N)</option>
                            </select>
                        </div>
                        <div class="form-row full-col">
                            <label for="instBio">약력 / 강의 소개</label>
                            <textarea id="instBio" name="bio" rows="2" placeholder="주요 강의 경력 및 소개를 입력하세요."></textarea>
                        </div>
                    </div>
                    <div class="btn-group" style="margin-top:8px; justify-content:flex-end;">
                        <button type="button" class="btn btn-new" id="btnFillFromSelectedUser">선택 회원 정보 불러오기</button>
                        <button type="submit" class="btn btn-inst">강사 등록</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
$(function() {
    function renderSessionActive(res) {
        var userNm = res.userNm || "시스템관리자";
        var userId = res.userId || "admin";
        var roleCd = res.roleCd || "ADMIN";

        $("#adminBadgeText").html("<strong>" + userNm + "</strong> (" + userId + ")");
        $("#sessionStatusBadge")
            .text("세션 활성 (LOGIN_USER 있음)")
            .removeClass("empty")
            .addClass("active");
        $("#viewSessionId").text(res.sessionId || "");
        $("#viewLoginUser").text(JSON.stringify({
            userId: userId,
            userNm: userNm,
            roleCd: roleCd
        }));
        if (res.maxInactiveInterval !== undefined) {
            $("#viewMaxInterval").text(res.maxInactiveInterval);
        }
    }

    function renderSessionCleared() {
        $("#adminBadgeText").html("<span>미로그인 (세션 없음)</span>");
        $("#sessionStatusBadge")
            .text("세션 없음")
            .removeClass("active")
            .addClass("empty");
        $("#viewSessionId").text("(초기화됨 - 다음 요청 시 새 세션 발급)");
        $("#viewLoginUser").text("없음");
    }

    function createAdminSession() {
        $.ajax({
            url: "<c:url value='/admin/session/init-admin'/>",
            type: "POST",
            dataType: "json",
            success: function(res) {
                if (res && res.success) {
                    renderSessionActive(res);
                    alert(res.message);
                } else {
                    alert((res && res.message) || "세션 생성에 실패했습니다.");
                }
            },
            error: function(xhr) {
                alert("세션 생성 요청 실패 (HTTP " + xhr.status + ")");
            }
        });
    }

    function clearAdminSession() {
        $.ajax({
            url: "<c:url value='/admin/session/clear'/>",
            type: "POST",
            dataType: "json",
            success: function(res) {
                if (res && res.success) {
                    renderSessionCleared();
                    alert(res.message);
                } else {
                    alert((res && res.message) || "세션 초기화에 실패했습니다.");
                }
            },
            error: function(xhr) {
                alert("세션 초기화 요청 실패 (HTTP " + xhr.status + ")");
            }
        });
    }

    $("#btnCreateAdminSession, #btnCreateAdminSessionCard").on("click", createAdminSession);
    $("#btnClearAdminSession, #btnClearAdminSessionCard").on("click", clearAdminSession);

    $("#userGrid").jqGrid({
        url: '<c:url value="/admin/api/users"/>',
        datatype: 'json',
        mtype: 'GET',
        postData: {
            searchRole: function() { return $("#searchRole").val(); },
            keyword: function() { return $("#keyword").val(); }
        },
        colModel: [
            { label: '아이디', name: 'userId', width: 100, key: true },
            { label: '성명', name: 'userNm', width: 90, align: 'center' },
            { label: '권한', name: 'roleCd', width: 80, align: 'center' },
            { label: '이메일', name: 'email', width: 160 },
            { label: '연락처', name: 'phone', width: 110, align: 'center' },
            { label: '가입구분', name: 'snsType', width: 70, align: 'center' },
            { label: '사용', name: 'useYn', width: 55, align: 'center' },
            { label: '등록일', name: 'regDtStr', width: 120, align: 'center' }
        ],
        pager: '#userPager',
        rowNum: 15,
        height: 400,
        autowidth: true,
        onSelectRow: function(id) {
            const row = $("#userGrid").jqGrid('getRowData', id);
            $("#editMode").val("UPDATE");
            $("#formTitle").text("계정 정보 수정 [" + row.userId + "]");
            $("#userId").val(row.userId).prop("readonly", true).css("background", "#f1f5f9");
            $("#userPw").val("");
            $("#pwHint").text("(변경 시에만 입력)");
            $("#userNm").val(row.userNm);
            $("#email").val(row.email);
            $("#phone").val(row.phone);
            $("#roleCd").val(row.roleCd);
            $("#useYn").val(row.useYn);
            $("#btnDelete").show();
        }
    });

    $("#btnSearch").click(() => $("#userGrid").trigger("reloadGrid"));
    $("#searchRole").change(() => $("#userGrid").trigger("reloadGrid"));
    $("#keyword").keypress(e => { if (e.which === 13) $("#userGrid").trigger("reloadGrid"); });

    $("#btnFillFromSelectedUser").click(function() {
        const selId = $("#userGrid").jqGrid('getGridParam', 'selrow');
        if (!selId) {
            alert("목록에서 회원을 먼저 선택해 주세요.");
            return;
        }
        const row = $("#userGrid").jqGrid('getRowData', selId);
        $("#instNm").val(row.userNm || "");
        $("#instPhoneNo").val(row.phone || "");
        $("#instEmail").val(row.email || "");
    });

    $("#btnReset").click(function() {
        $("#editMode").val("INSERT");
        $("#formTitle").text("계정 신규 등록");
        $("#userId").val("").prop("readonly", false).css("background", "#fff");
        $("#userPw").val("");
        $("#pwHint").text("(AES-256 암호화 저장)");
        $("#userNm").val("");
        $("#email").val("");
        $("#phone").val("");
        $("#roleCd").val("ADMIN");
        $("#useYn").val("Y");
        $("#btnDelete").hide();
        $("#userGrid").jqGrid('resetSelection');
    });

    $("#btnSave").click(function() {
        const mode = $("#editMode").val();
        const payload = {
            userId: $("#userId").val().trim(),
            userPw: $("#userPw").val(),
            userNm: $("#userNm").val().trim(),
            email: $("#email").val().trim(),
            phone: $("#phone").val().trim(),
            roleCd: $("#roleCd").val(),
            useYn: $("#useYn").val()
        };

        if (!payload.userId || !payload.userNm) {
            return alert("아이디와 성명은 필수 입력입니다.");
        }

        const url = (mode === "INSERT")
            ? '<c:url value="/admin/api/users/insert"/>'
            : '<c:url value="/admin/api/users/update"/>';
        $.ajax({
            url: url,
            type: "POST",
            contentType: "application/json",
            data: JSON.stringify(payload),
            success: function(res) {
                alert(res.message);
                if (res.success) {
                    $("#btnReset").click();
                    $("#userGrid").trigger("reloadGrid");
                }
            }
        });
    });

    $("#btnDelete").click(function() {
        const userId = $("#userId").val();
        if (!confirm("[" + userId + "] 계정을 삭제하시겠습니까?")) return;

        $.post('<c:url value="/admin/api/users/delete/"/>' + userId, function(res) {
            alert(res.message);
            if (res.success) {
                $("#btnReset").click();
                $("#userGrid").trigger("reloadGrid");
            }
        });
    });
});
</script>
</body>
</html>