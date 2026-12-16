<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
    <title>PASS 휴대폰 본인인증 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; padding: 20px 0; }
        .pass-box { background: #fff; padding: 36px; border-radius: 10px; width: 460px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .pass-box h2 { margin-top: 0; text-align: center; color: #1e293b; margin-bottom: 6px; }
        .pass-badge { text-align: center; font-size: 12px; font-weight: bold; color: #b91c1c; background: #fef2f2; border: 1px solid #fecaca; padding: 5px 10px; border-radius: 999px; width: fit-content; margin: 0 auto 14px; }
        .desc { text-align: center; font-size: 13px; color: #64748b; margin-bottom: 20px; line-height: 1.5; }
        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-size: 13px; font-weight: bold; color: #334155; margin-bottom: 5px; }
        .form-group input, .form-group select { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 6px; }
        .btn-pass-req { width: 100%; padding: 11px; background: #dc2626; color: #fff; border: none; border-radius: 6px; font-size: 14px; font-weight: bold; cursor: pointer; }
        .btn-pass-req:hover { background: #b91c1c; }
        .pass-waiting { display: none; background: #fff1f2; border: 1px solid #fecdd3; border-radius: 8px; padding: 14px; margin-top: 14px; font-size: 13px; color: #881337; line-height: 1.5; }
        .timer { font-size: 12px; color: #b91c1c; font-weight: bold; margin-top: 6px; }
        .btn-row { display: flex; gap: 10px; margin-top: 20px; }
        .btn-back { flex: 1; padding: 12px; background: #94a3b8; color: #fff; border: none; border-radius: 6px; font-size: 14px; cursor: pointer; font-weight: bold; text-align: center; text-decoration: none; }
        .btn-next { flex: 2; padding: 12px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; }
    </style>
</head>
<body>
<div class="pass-box">
    <div class="pass-badge">PASS 본인인증</div>
    <h2>휴대폰 본인인증</h2>
    <div class="desc">
        본인 명의 스마트폰의 <strong>PASS 앱</strong> 알림을 통해<br/>
        본인인증을 진행해 주세요.
    </div>

    <c:if test="${not empty passError}">
        <div style="color:#dc2626; font-size:13px; margin-bottom:12px; text-align:center; font-weight:bold;">${passError}</div>
    </c:if>

    <div class="form-group">
        <label>통신사 *</label>
        <select id="carrier">
            <option value="">통신사 선택</option>
            <option value="SKT">SKT PASS</option>
            <option value="KT">KT PASS</option>
            <option value="LGU">LGU+ PASS</option>
            <option value="MVNO">알뜰폰(MVNO) PASS</option>
        </select>
    </div>

    <div class="form-group">
        <label>성명 *</label>
        <input type="text" id="userNm" placeholder="실명 입력" />
    </div>

    <div class="form-group">
        <label>휴대폰 번호 *</label>
        <input type="text" id="phone" placeholder="010-0000-0000" maxlength="13" />
    </div>

    <button type="button" class="btn-pass-req" id="btnPassReq">PASS 인증 요청</button>

    <div class="pass-waiting" id="passWaitingBox">
        <div><strong>PASS 인증 요청이 발송되었습니다.</strong></div>
        <div>스마트폰 PASS 앱에서 인증을 승인한 뒤 아래 <strong>인증 완료 및 다음</strong> 버튼을 눌러주세요.</div>
        <div class="timer" id="timerText">인증 대기 시간: 03:00</div>
    </div>

    <div class="btn-row">
        <a href="/auth/ageCheck" class="btn-back">이전</a>
        <button type="button" class="btn-next" id="btnPassComplete">인증 완료 및 다음</button>
    </div>
</div>

<script>
$(function() {
    let currentTxId = "";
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
                $("#timerText").text("PASS 인증 유효시간(3분)이 만료되었습니다. 다시 요청해 주세요.");
                return;
            }
            updateTimerLabel();
        }, 1000);
    }

    function updateTimerLabel() {
        const min = String(Math.floor(remainSec / 60)).padStart(2, "0");
        const sec = String(remainSec % 60).padStart(2, "0");
        $("#timerText").text("인증 대기 시간: " + min + ":" + sec);
    }

    $("#btnPassReq").click(function() {
        const carrier = $("#carrier").val();
        const userNm = $("#userNm").val().trim();
        const phone = $("#phone").val().trim();

        $.post("/auth/pass/request", { carrier: carrier, userNm: userNm, phone: phone }, function(res) {
            alert(res.message);
            if (res.success) {
                currentTxId = res.txId;
                $("#passWaitingBox").slideDown(150);
                startTimer();
            }
        });
    });

    $("#btnPassComplete").click(function() {
        if (!currentTxId) {
            return alert("먼저 PASS 인증 요청을 진행해 주세요.");
        }

        $.post("/auth/pass/complete", { txId: currentTxId, authResultCode: "0000" }, function(res) {
            if (res.success) {
                clearInterval(timerInterval);
                alert("PASS 본인인증이 완료되었습니다.");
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