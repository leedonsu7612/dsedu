<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>로그인 - dsedu</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        body { font-family: 'Malgun Gothic', sans-serif; background: #e2e8f0; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .login-box { background: #fff; padding: 36px; border-radius: 10px; width: 360px; box-shadow: 0 6px 20px rgba(0,0,0,0.1); }
        .login-box h2 { margin-top: 0; text-align: center; color: #1e293b; }
        .form-group { margin-bottom: 14px; }
        .form-group input { width: 100%; padding: 10px; box-sizing: border-box; border: 1px solid #cbd5e1; border-radius: 6px; }
        .btn-login { width: 100%; padding: 11px; background: #2563eb; color: #fff; border: none; border-radius: 6px; font-size: 15px; cursor: pointer; font-weight: bold; }
        .btn-kakao { display: block; text-align: center; margin-top: 12px; padding: 11px; background: #fee500; color: #191919; text-decoration: none; border-radius: 6px; font-weight: bold; }
    </style>
</head>
<body>
<div class="login-box">
    <h2>DSEDU 교육포털</h2>
    <div class="form-group">
        <input type="text" id="userId" placeholder="아이디" />
    </div>
    <div class="form-group">
        <input type="password" id="userPw" placeholder="비밀번호" />
    </div>
    <button type="button" class="btn-login" id="btnLogin">로그인</button>
    <a href="/auth/kakao" class="btn-kakao">카카오 간편로그인</a>
    <div style="text-align:center; margin-top:14px;">
            <a href="/auth/ageCheck" style="font-size:13px; color:#2563eb; text-decoration:none; font-weight:bold;">
                회원가입
            </a>
     </div>
</div>

<script>
$("#btnLogin").click(function() {
    $.ajax({
        url: '/auth/loginProc',
        type: 'POST',
        data: { userId: $("#userId").val(), userPw: $("#userPw").val() },
        success: function(res) {
            if (res.success) {
                location.href = res.redirectUrl;
            } else {
                alert(res.message);
            }
        }
    });
});
</script>
</body>
</html>
