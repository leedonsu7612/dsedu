<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>휴대폰 본인인증 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; padding: 20px 0; }
        .auth-box { background: #fff; padding: 36px; border-radius: 10px; width: 450px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .auth-box h2 { margin-top: 0; text-align: center; color: #1e293b; }
        .desc { text-align: center; font-size: 13px; color: #64748b; margin-bottom: 22px; line-height: 1.5; }
        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-size: 13px; font-weight: bold; color: #334155; margin-bottom: 5px; }
        .form-group input, .form-group select { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 6px; }
        .inline-row { display: flex; gap: 8px; }
        .btn-sub { white-space: nowrap; padding: 0 14px; background: #475569; color: #fff; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; }
        .btn-sub:hover { background: #334155; }
        .timer { font-size: 12px; color: #dc2626; font-weight: bold; margin-top: 4px; }
        .dev-hint { font-size: 12px; color: #0369a1; background: #f0f9ff; padding: 8px 10px; border-radius: 6px; margin-top: 6px; display: none; }
        .btn-row { display: flex; gap: 10px; margin-top: 20px; }
        .btn-back { flex: 1; padding: 12px; background: #94a3b8; color: #fff; border: none; border-radius: 6px; font-size: 14px; cursor: pointer; font-weight: bold; text-align: center; text-decoration: none; }
        .btn-next { flex: 2; padding: 12px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; }
    </style>
</head>
<body>
<div class="auth-box">
    <h2>휴대폰 본인인증</h2>
    <div class="desc">
        안전한 회원가입을 위해 본인 명의의<br/>
        휴대폰 번호로 인증을 진행해 주세요.
    </div>

    <div class="form-group">
        <label>통신사 *</label>
        <select id="carrier">
            <option value="">통신사 선택</option>
            <option value="SKT">SKT</option>
            <option value="KT">KT</option>
            <option value="LGU">LGU+</option>
            <option value="MVNO">알뜰폰(MVNO)</option>
        </select>
    </div>

    <div class="form-group">
        <label>성명 *</label>
        <input type="text" id="userNm" placeholder="본인 성명 입력" />
    </div>

    <div class="form-group">
        <label>휴대폰 번호 *</label>
        <div class="inline-row">
            <input type="text" id="phone" placeholder="010-0000-0000" maxlength="13" />
            <button type="button" class="btn-sub" id="btnSendCode">인증번호 발송</button>
        </div>
        <div class="dev-hint" id="devHint"></div>
    </div>

    <div class="form-group" id="codeGroup" style="display:none;">
        <label>인증번호 (6자리) *</label>
        <input type="text" id="authCode" placeholder="인증번호 6자리 입력" maxlength="6" />
        <div class="timer" id="timerText">남은 시간: 03:00</div>
    </div>

    <div class="btn-row">
        <a href="/auth/ageCheck" class="btn-back">이전</a>
        <button type="button" class="btn-next" id="btnVerify">인증 완료 및 다음</button>
    </div>
</div>

<script>
$(function() {
    let timerInterval = null;
    let remainSec = 180;

    $("#phone").on("input", function() {
        let val = $(this).val().replace(/[^0-9]/g, "");
        if (val.length > 3 && val.length <= 7) {
            val = val.slice(0, 3) + "-" + val.slice(3);
        } else if (val.length > 7) {
            val = val.slice(0, 3) + "-" + val.slice(3, 7) + "-" + val.slice(7, 11);
        }
        $(this).val(val);
    });

    function startTimer() {
        clearInterval(timerInterval);
        remainSec = 180;
        updateTimerLabel();
        timerInterval = setInterval(function() {
            remainSec--;
            if (remainSec <= 0) {
                clearInterval(timerInterval);
                $("#timerText").text("인증번호가 만료되었습니다. 재발송해 주세요.");
                return;
            }
            updateTimerLabel();
        }, 1000);
    }

    function updateTimerLabel() {
        const min = String(Math.floor(remainSec / 60)).padStart(2, "0");
        const sec = String(remainSec % 60).padStart(2, "0");
        $("#timerText").text("남은 시간: " + min + ":" + sec);
    }

    $("#btnSendCode").click(function() {
        const carrier = $("#carrier").val();
        const userNm = $("#userNm").val().trim();
        const phone = $("#phone").val().trim();

        $.post("/auth/phoneAuth/send", { carrier: carrier, userNm: userNm, phone: phone }, function(res) {
            alert(res.message);
            if (res.success) {
                $("#codeGroup").slideDown(150);
                $("#authCode").val("").focus();
                if (res.devCode) {
                    $("#devHint").show().text("[개발/테스트 안내] 발송된 인증번호: " + res.devCode);
                }
                startTimer();
            }
        });
    });

    $("#btnVerify").click(function() {
        const authCode = $("#authCode").val().trim();
        if (!authCode) {
            return alert("인증번호를 입력해 주세요.");
        }

        $.post("/auth/phoneAuth/verify", { authCode: authCode }, function(res) {
            if (res.success) {
                clearInterval(timerInterval);
                alert("휴대폰 본인인증이 완료되었습니다.");
                location.href = res.redirectUrl;
            } else {
                alert(res.message);
            }
        });
    });
});
</script>
</body>
</html>