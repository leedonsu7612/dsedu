<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>회원가입 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <!-- 다음(카카오) 우편번호 검색 API -->
    <script src="//t1.kakaocdn.net/mapjsapi/bundle/postcode/prod/postcode.v2.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; padding: 20px 0; }
        .reg-box { background: #fff; padding: 36px; border-radius: 10px; width: 440px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .reg-box h2 { margin-top: 0; text-align: center; color: #1e293b; margin-bottom: 8px; }
        .step-badge { text-align: center; font-size: 12px; color: #2563eb; background: #eff6ff; padding: 6px 10px; border-radius: 999px; margin-bottom: 18px; font-weight: bold; }
        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-size: 13px; font-weight: bold; color: #334155; margin-bottom: 5px; }
        .form-group input { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 6px; }
        .form-group input[readonly] { background: #f8fafc; color: #475569; }
        .inline-row { display: flex; gap: 8px; }
        .btn-sub { white-space: nowrap; padding: 0 14px; background: #475569; color: #fff; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; }
        .btn-sub:hover { background: #334155; }
        .msg-ok { font-size: 12px; color: #059669; margin-top: 4px; }
        .msg-err { font-size: 12px; color: #dc2626; margin-top: 4px; }
        .btn-submit { width: 100%; padding: 12px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; margin-top: 8px; }
        .btn-submit:hover { background: #1d4ed8; }
        .link-login { display: block; text-align: center; margin-top: 14px; font-size: 13px; color: #475569; text-decoration: none; }
        .link-login:hover { text-decoration: underline; }
    </style>
</head>
<body>
<div class="reg-box">
    <h2>DSEDU 회원가입</h2>
    <div class="step-badge">14세 확인 → 휴대폰 본인인증 → 약관 동의 → 정보 입력</div>

    <div class="form-group">
        <label>아이디 *</label>
        <div class="inline-row">
            <input type="text" id="userId" placeholder="영문/숫자 아이디 입력" />
            <button type="button" class="btn-sub" id="btnCheckId">중복확인</button>
        </div>
        <div id="idCheckMsg"></div>
    </div>

    <div class="form-group">
        <label>비밀번호 * <span style="font-weight:normal; color:#64748b;">(AES-256 암호화)</span></label>
        <input type="password" id="userPw" placeholder="비밀번호 (4자 이상)" />
    </div>

    <div class="form-group">
        <label>비밀번호 확인 *</label>
        <input type="password" id="userPwConfirm" placeholder="비밀번호 재입력" />
        <div id="pwCheckMsg"></div>
    </div>

    <div class="form-group">
        <label>성명 * <c:if test="${not empty verifiedName}"><span style="font-weight:normal; color:#059669;">(본인인증 완료)</span></c:if></label>
        <input type="text" id="userNm" value="${verifiedName}" placeholder="실명 입력" <c:if test="${not empty verifiedName}">readonly</c:if> />
    </div>

    <div class="form-group">
        <label>이메일 <span style="font-weight:normal; color:#64748b;">(AES-256 암호화)</span></label>
        <input type="email" id="email" placeholder="example@dsedu.com" />
    </div>

    <div class="form-group">
        <label>연락처 <span style="font-weight:normal; color:#64748b;">(AES-256 암호화)</span></label>
        <input type="text" id="phone" value="${verifiedPhone}" placeholder="010-0000-0000" maxlength="13" <c:if test="${not empty verifiedPhone}">readonly</c:if> />
    </div>

    <!-- 주소 검색 및 입력 영역 -->
    <div class="form-group">
        <label>주소</label>
        <div class="inline-row" style="margin-bottom:6px;">
            <input type="text" id="zipCode" placeholder="우편번호" readonly />
            <button type="button" class="btn-sub" id="btnAddrSearch">주소검색</button>
        </div>
        <input type="text" id="addr" placeholder="기본주소 (주소검색 버튼 클릭)" readonly style="margin-bottom:6px;" />
        <input type="text" id="addrDtl" placeholder="상세주소 입력 (예: 101동 1204호 / AES-256 암호화)" />
    </div>

    <button type="button" class="btn-submit" id="btnRegister">가입하기</button>
    <a href="/auth/login" class="link-login">이미 계정이 있으신가요? 로그인으로 이동</a>
</div>

<script>
$(function() {
    let isIdChecked = false;

    $("#userId").on("input", function() {
        isIdChecked = false;
        $("#idCheckMsg").text("");
    });

    $("#btnCheckId").click(function() {
        const userId = $("#userId").val().trim();
        if (!userId) return alert("아이디를 입력하세요.");

        $.get("/auth/checkId", { userId: userId }, function(res) {
            if (res.available) {
                isIdChecked = true;
                $("#idCheckMsg").attr("class", "msg-ok").text(res.message);
            } else {
                isIdChecked = false;
                $("#idCheckMsg").attr("class", "msg-err").text(res.message);
            }
        });
    });

    $("#userPw, #userPwConfirm").on("input", function() {
        const pw = $("#userPw").val();
        const pw2 = $("#userPwConfirm").val();
        if (!pw2) {
            $("#pwCheckMsg").text("");
            return;
        }
        if (pw === pw2) {
            $("#pwCheckMsg").attr("class", "msg-ok").text("비밀번호가 일치합니다.");
        } else {
            $("#pwCheckMsg").attr("class", "msg-err").text("비밀번호가 일치하지 않습니다.");
        }
    });

    $("#phone").on("input", function() {
        if ($(this).prop("readonly")) return;
        let val = $(this).val().replace(/[^0-9]/g, "");
        if (val.length > 3 && val.length <= 7) {
            val = val.slice(0, 3) + "-" + val.slice(3);
        } else if (val.length > 7) {
            val = val.slice(0, 3) + "-" + val.slice(3, 7) + "-" + val.slice(7, 11);
        }
        $(this).val(val);
    });

    // 다음(카카오) 우편번호 주소 검색 팝업 호출
    $("#btnAddrSearch").click(function() {
        new daum.Postcode({
            oncomplete: function(data) {
                let fullAddr = (data.userSelectedType === 'R') ? data.roadAddress : data.jibunAddress;

                let extraAddr = '';
                if (data.userSelectedType === 'R') {
                    if (data.bname !== '' && /[동|로|가]$/g.test(data.bname)) {
                        extraAddr += data.bname;
                    }
                    if (data.buildingName !== '' && data.apartment === 'Y') {
                        extraAddr += (extraAddr !== '' ? ', ' + data.buildingName : data.buildingName);
                    }
                    if (extraAddr !== '') {
                        fullAddr += ' (' + extraAddr + ')';
                    }
                }

                $("#zipCode").val(data.zonecode);
                $("#addr").val(fullAddr);
                $("#addrDtl").focus();
            }
        }).open();
    });

    $("#btnRegister").click(function() {
        const userId = $("#userId").val().trim();
        const userPw = $("#userPw").val();
        const userPwConfirm = $("#userPwConfirm").val();
        const userNm = $("#userNm").val().trim();

        if (!userId) return alert("아이디를 입력하세요.");
        if (!isIdChecked) return alert("아이디 중복확인을 진행해 주세요.");
        if (userPw.length < 4) return alert("비밀번호는 4자 이상 입력하세요.");
        if (userPw !== userPwConfirm) return alert("비밀번호 확인이 일치하지 않습니다.");
        if (!userNm) return alert("성명을 입력하세요.");

        $.ajax({
            url: "/auth/registerProc",
            type: "POST",
            contentType: "application/json",
            data: JSON.stringify({
                userId: userId,
                userPw: userPw,
                userNm: userNm,
                email: $("#email").val().trim(),
                phone: $("#phone").val().trim(),
                zipCode: $("#zipCode").val().trim(),
                addr: $("#addr").val().trim(),
                addrDtl: $("#addrDtl").val().trim()
            }),
            success: function(res) {
                alert(res.message);
                if (res.success) {
                    location.href = "/auth/login";
                }
            }
        });
    });
});
</script>
</body>
</html>