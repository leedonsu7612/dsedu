<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>수료증 - <c:out value="${certInfo.courseNm}" /></title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            padding: 24px 16px;
            background: #eef2f6;
            font-family: 'Malgun Gothic', 'Apple SD Gothic Neo', sans-serif;
            color: #0f172a;
        }

        .action-bar {
            max-width: 820px;
            margin: 0 auto 16px auto;
            display: flex;
            justify-content: flex-end;
            gap: 10px;
        }

        .btn {
            height: 38px;
            padding: 0 18px;
            border: none;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
        }
        .btn-print { background: #1d4ed8; color: #fff; }
        .btn-print:hover { background: #1e40af; }
        .btn-close { background: #cbd5e1; color: #0f172a; }
        .btn-close:hover { background: #94a3b8; }

        .cert-sheet {
            max-width: 820px;
            margin: 0 auto;
            background: #ffffff;
            border: 2px solid #1e3a8a;
            border-radius: 6px;
            padding: 48px 52px;
            box-shadow: 0 12px 28px rgba(15, 23, 42, 0.08);
            position: relative;
        }

        .cert-inner {
            border: 1px solid #93c5fd;
            padding: 36px 40px;
        }

        .cert-top-no {
            font-size: 13px;
            font-weight: 700;
            color: #334155;
            margin-bottom: 18px;
        }

        .cert-title {
            text-align: center;
            font-size: 34px;
            font-weight: 800;
            letter-spacing: 14px;
            color: #0f172a;
            margin: 8px 0 36px 0;
        }

        .info-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 28px;
            font-size: 14px;
        }
        .info-table th,
        .info-table td {
            border: 1px solid #cbd5e1;
            padding: 12px 16px;
            line-height: 1.5;
        }
        .info-table th {
            width: 160px;
            background: #f8fafc;
            color: #334155;
            font-weight: 700;
            text-align: left;
        }
        .info-table td {
            background: #fff;
            color: #0f172a;
        }

        .cert-statement {
            text-align: center;
            font-size: 16px;
            line-height: 1.85;
            color: #1e293b;
            margin: 28px 0 36px 0;
        }

        .issue-date {
            text-align: center;
            font-size: 16px;
            font-weight: 700;
            color: #0f172a;
            margin-bottom: 28px;
        }

        .issuer-org {
            text-align: center;
            font-size: 22px;
            font-weight: 800;
            letter-spacing: 6px;
            color: #1e3a8a;
        }

        @media print {
            body {
                background: #ffffff;
                padding: 0;
            }
            .action-bar {
                display: none !important;
            }
            .cert-sheet {
                max-width: 100%;
                box-shadow: none;
                border-radius: 0;
                padding: 20px;
            }
        }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<div class="action-bar">
    <button type="button" id="btnPrintCert" class="btn btn-print">수료증 인쇄</button>
    <a href="${ctx}/user/myHistory" class="btn btn-close">수강이력으로 돌아가기</a>
</div>

<div class="cert-sheet">
    <div class="cert-inner">
        <div class="cert-top-no">
            발급번호 : <c:out value="${certInfo.certNo}" />
        </div>

        <h1 class="cert-title">수 료 증</h1>

        <table class="info-table">
            <tbody>
            <tr>
                <th>과정명</th>
                <td><strong><c:out value="${certInfo.courseNm}" /></strong></td>
            </tr>
            <c:if test="${not empty certInfo.userNm or not empty certInfo.userId}">
                <tr>
                    <th>수료자</th>
                    <td>
                        <c:out value="${not empty certInfo.userNm ? certInfo.userNm : certInfo.userId}" />
                        <c:if test="${not empty certInfo.userId}">
                            (<c:out value="${certInfo.userId}" />)
                        </c:if>
                    </td>
                </tr>
            </c:if>
            <tr>
                <th>교육기간</th>
                <td><c:out value="${certInfo.eduPeriod}" /></td>
            </tr>
            <tr>
                <th>진도율</th>
                <td><c:out value="${certInfo.progressRate}" />%</td>
            </tr>
            <tr>
                <th>수료일자</th>
                <td><c:out value="${certInfo.completeDt}" /></td>
            </tr>
            </tbody>
        </table>

        <p class="cert-statement">
            위 사람은 본 교육원에서 개설한 <strong><c:out value="${certInfo.courseNm}" /></strong> 과정을<br />
            소정의 교육기간 동안 성실히 이수하였으므로 이 증서를 수여합니다.
        </p>

        <div class="issue-date">
            <c:out value="${certInfo.issueDateStr}" />
        </div>

        <div class="issuer-org">DSEDU 교육원장</div>
    </div>
</div>

<script>
jQuery(function($) {
    $('#btnPrintCert').on('click', function() {
        window.print();
    });
});
</script>
</body>
</html>