<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>연령 확인 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; padding: 20px 0; }
        .age-box { background: #fff; padding: 36px; border-radius: 10px; width: 460px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .age-box h2 { margin-top: 0; text-align: center; color: #1e293b; }
        .desc { text-align: center; font-size: 13px; color: #64748b; margin-bottom: 22px; line-height: 1.5; }
        .choice-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 18px; }
        .choice-card {
            border: 2px solid #cbd5e1; border-radius: 8px; padding: 18px 12px; text-align: center;
            cursor: pointer; transition: all 0.15s; background: #f8fafc;
        }
        .choice-card.active { border-color: #2563eb; background: #eff6ff; color: #1d4ed8; font-weight: bold; }
        .choice-card input[type="radio"] { display: none; }
        .guardian-box {
            display: none; background: #f8fafc; border: 1px solid #cbd5e1; border-radius: 8px;
            padding: 16px; margin-bottom: 18px;
        }
        .guardian-box .form-row { margin-bottom: 10px; }
        .guardian-box label { display: block; font-size: 12px; font-weight: bold; color: #334155; margin-bottom: 4px; }
        .guardian-box input[type="text"] { width: 100%; padding: 8px; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 5px; }
        .btn-row { display: flex; gap: 10px; margin-top: 10px; }
        .btn-cancel { flex: 1; padding: 12px; background: #94a3b8; color: #fff; border: none; border-radius: 6px; font-size: 14px; cursor: pointer; font-weight: bold; text-align: center; text-decoration: none; }
        .btn-next { flex: 2; padding: 12px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; }
    </style>
</head>
<body>
<div class="age-box">
    <h2>회원 연령 확인</h2>
    <div class="desc">
        원활한 회원가입 및 개인정보 보호를 위해<br/>
        만 14세 미만 여부를 먼저 선택해 주세요.
    </div>

    <div class="choice-grid">
        <label class="choice-card" id="cardUnder14">
            <input type="radio" name="ageGroup" value="UNDER_14" />
            <div style="font-size:16px;">14세 미만</div>
            <div style="font-size:12px; color:#64748b; margin-top:4px;">법정대리인 동의 필요</div>
        </label>

        <label class="choice-card" id="cardOver14">
            <input type="radio" name="ageGroup" value="OVER_14" />
            <div style="font-size:16px;">14세 이상</div>
            <div style="font-size:12px; color:#64748b; margin-top:4px;">본인 가입 진행</div>
        </label>
    </div>

    <div class="guardian-box" id="guardianBox">
        <div class="form-row">
            <label>법정대리인 성명 *</label>
            <input type="text" id="guardianName" placeholder="보호자 성명 입력" />
        </div>
        <div class="form-row">
            <label>법정대리인 연락처 *</label>
            <input type="text" id="guardianPhone" placeholder="010-0000-0000" maxlength="13" />
        </div>
        <div>
            <label style="font-weight:normal; cursor:pointer;">
                <input type="checkbox" id="guardianAgree" /> 만 14세 미만 아동의 회원가입 및 개인정보 제공에 법정대리인으로서 동의합니다.
            </label>
        </div>
    </div>

    <div class="btn-row">
        <a href="/auth/login" class="btn-cancel">취소</a>
        <button type="button" class="btn-next" id="btnNext">다음 (개인정보 동의)</button>
    </div>
</div>

<script>
$(function() {
    $("input[name='ageGroup']").change(function() {
        const val = $(this).val();
        $(".choice-card").removeClass("active");
        if (val === "UNDER_14") {
            $("#cardUnder14").addClass("active");
            $("#guardianBox").slideDown(150);
        } else {
            $("#cardOver14").addClass("active");
            $("#guardianBox").slideUp(150);
        }
    });

    $("#guardianPhone").on("input", function() {
        let val = $(this).val().replace(/[^0-9]/g, "");
        if (val.length > 3 && val.length <= 7) {
            val = val.slice(0, 3) + "-" + val.slice(3);
        } else if (val.length > 7) {
            val = val.slice(0, 3) + "-" + val.slice(3, 7) + "-" + val.slice(7, 11);
        }
        $(this).val(val);
    });

    $("#btnNext").click(function() {
        const ageGroup = $("input[name='ageGroup']:checked").val();
        if (!ageGroup) {
            return alert("14세 미만 또는 14세 이상을 선택해 주세요.");
        }

        const payload = {
            ageGroup: ageGroup,
            guardianName: $("#guardianName").val().trim(),
            guardianPhone: $("#guardianPhone").val().trim(),
            guardianAgree: $("#guardianAgree").is(":checked")
        };

        $.post("/auth/ageCheckProc", payload, function(res) {
            if (res.success) {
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