<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>약관 및 개인정보 동의 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; min-height: 100vh; margin: 0; padding: 20px 0; }
        .terms-box { background: #fff; padding: 36px; border-radius: 10px; width: 480px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .terms-box h2 { margin-top: 0; text-align: center; color: #1e293b; }
        .all-agree { background: #f1f5f9; padding: 12px 14px; border-radius: 6px; margin-bottom: 18px; font-weight: bold; color: #0f172a; }
        .term-item { margin-bottom: 16px; }
        .term-header { display: flex; align-items: center; gap: 6px; font-size: 14px; font-weight: bold; color: #334155; margin-bottom: 6px; }
        .req { color: #dc2626; font-size: 12px; }
        .opt { color: #64748b; font-size: 12px; }
        .term-content {
            height: 95px; overflow-y: auto; border: 1px solid #cbd5e1; border-radius: 6px;
            padding: 10px; font-size: 12px; line-height: 1.6; color: #475569; background: #f8fafc;
        }
        .btn-row { display: flex; gap: 10px; margin-top: 20px; }
        .btn-cancel { flex: 1; padding: 12px; background: #94a3b8; color: #fff; border: none; border-radius: 6px; font-size: 14px; cursor: pointer; font-weight: bold; text-align: center; text-decoration: none; }
        .btn-next { flex: 2; padding: 12px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; }
        .btn-next:hover { background: #1d4ed8; }
    </style>
</head>
<body>
<div class="terms-box">
    <h2>약관 및 개인정보 동의</h2>

    <div class="all-agree">
        <label style="cursor:pointer;">
            <input type="checkbox" id="chkAll" /> 전체 약관에 모두 동의합니다.
        </label>
    </div>

    <div class="term-item">
        <div class="term-header">
            <input type="checkbox" class="chk-item" id="agreeService" />
            <label for="agreeService" style="cursor:pointer;">서비스 이용약관 동의 <span class="req">(필수)</span></label>
        </div>
        <div class="term-content">
            제1조 (목적)<br/>
            본 약관은 DSEDU 교육포털이 제공하는 온라인/오프라인 교육과정 신청, 수강, 수료증 발급 등 제반 서비스의 이용 조건 및 절차에 관한 사항을 규정함을 목적으로 합니다.<br/>
            제2조 (회원의 의무)<br/>
            회원은 본인의 계정 정보를 타인에게 양도하거나 대여할 수 없으며, 허위 정보를 기재해서는 안 됩니다.
        </div>
    </div>

    <div class="term-item">
        <div class="term-header">
            <input type="checkbox" class="chk-item" id="agreePrivacy" />
            <label for="agreePrivacy" style="cursor:pointer;">개인정보 수집 및 이용 동의 <span class="req">(필수)</span></label>
        </div>
        <div class="term-content">
            1. 수집 항목: 아이디, 비밀번호(AES-256 암호화), 성명, 이메일(AES-256 암호화), 연락처(AES-256 암호화), 우편번호, 주소(상세주소 AES-256 암호화)<br/>
            2. 수집 및 이용 목적: 회원 식별, 교육과정 수강 관리, 수료증 발급 및 본인 확인<br/>
            3. 보유 및 이용 기간: 회원 탈퇴 시까지 (단, 관련 법령에 따라 보존할 필요가 있는 경우 해당 기간 동안 보관)<br/>
            ※ 귀하는 개인정보 수집·이용에 대한 동의를 거부할 권리가 있으나, 필수 항목 동의 거부 시 회원가입이 제한됩니다.
        </div>
    </div>

    <div class="term-item">
        <div class="term-header">
            <input type="checkbox" class="chk-item" id="agreeMarketing" />
            <label for="agreeMarketing" style="cursor:pointer;">교육 안내 및 이벤트 정보 수신 동의 <span class="opt">(선택)</span></label>
        </div>
        <div class="term-content">
            신규 개설 교육과정 안내, 수료 일정 알림 및 교육원 소식을 이메일 또는 문자로 받아보실 수 있습니다. 선택 항목에 동의하지 않으셔도 회원가입 및 기본 서비스 이용에는 제한이 없습니다.
        </div>
    </div>

    <div class="btn-row">
        <a href="/auth/login" class="btn-cancel">취소</a>
        <button type="button" class="btn-next" id="btnNext">동의하고 회원가입 이동</button>
    </div>
</div>

<script>
$(function() {
    // 전체 동의 체크박스 제어
    $("#chkAll").change(function() {
        $(".chk-item").prop("checked", $(this).is(":checked"));
    });

    // 개별 체크박스 변경 시 전체 동의 상태 동기화
    $(".chk-item").change(function() {
        const total = $(".chk-item").length;
        const checked = $(".chk-item:checked").length;
        $("#chkAll").prop("checked", total === checked);
    });

    // 동의 확인 후 회원가입 폼으로 이동
    $("#btnNext").click(function() {
        const agreeService = $("#agreeService").is(":checked");
        const agreePrivacy = $("#agreePrivacy").is(":checked");
        const agreeMarketing = $("#agreeMarketing").is(":checked");

        if (!agreeService) {
            alert("서비스 이용약관(필수)에 동의해 주세요.");
            $("#agreeService").focus();
            return;
        }
        if (!agreePrivacy) {
            alert("개인정보 수집 및 이용(필수)에 동의해 주세요.");
            $("#agreePrivacy").focus();
            return;
        }

        $.ajax({
            url: "/auth/termsProc",
            type: "POST",
            data: {
                agreeService: agreeService,
                agreePrivacy: agreePrivacy,
                agreeMarketing: agreeMarketing
            },
            success: function(res) {
                if (res.success) {
                    location.href = res.redirectUrl;
                } else {
                    alert(res.message);
                }
            }
        });
    });
});
</script>
</body>
</html>