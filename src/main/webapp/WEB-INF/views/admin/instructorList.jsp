<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <title>강사 관리 및 등록 - dsedu 관리자</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; padding: 28px 20px; background: #f4f6f9; color: #1e293b; }
        .wrap { max-width: 1080px; margin: 0 auto; }
        .top-bar { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; gap: 12px; flex-wrap: wrap; }
        .top-bar h1 { margin: 0; font-size: 22px; }
        .card { background: #fff; border-radius: 8px; padding: 20px 24px; box-shadow: 0 2px 6px rgba(0,0,0,0.06); margin-bottom: 20px; }
        .card h2 { margin: 0 0 16px; font-size: 16px; border-bottom: 1px solid #e2e8f0; padding-bottom: 10px; }
        .form-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; }
        .form-group { display: flex; flex-direction: column; gap: 6px; }
        .form-group.full { grid-column: 1 / -1; }
        label { font-size: 13px; font-weight: bold; color: #334155; }
        input[type="text"], input[type="email"], select, textarea {
            padding: 9px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; font-family: 'Malgun Gothic', sans-serif;
        }
        textarea { min-height: 76px; resize: vertical; }
        .form-actions { margin-top: 16px; display: flex; justify-content: flex-end; gap: 10px; }
        .filter-form { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin-bottom: 16px; }
        .btn { padding: 8px 16px; border: none; border-radius: 6px; font-size: 13px; font-weight: bold; cursor: pointer; text-decoration: none; display: inline-block; }
        .btn-primary { background: #2563eb; color: #fff; }
        .btn-primary:hover { background: #1d4ed8; }
        .btn-secondary { background: #e2e8f0; color: #1e293b; }
        .btn-secondary:hover { background: #cbd5e1; }
        table.data-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        table.data-table th, table.data-table td { padding: 11px 12px; border-bottom: 1px solid #e2e8f0; text-align: left; }
        table.data-table th { background: #f8fafc; color: #334155; font-weight: bold; }
        .alert-ok { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; padding: 12px 16px; border-radius: 6px; margin-bottom: 16px; font-size: 13px; font-weight: bold; }
        .alert-err { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; padding: 12px 16px; border-radius: 6px; margin-bottom: 16px; font-size: 13px; font-weight: bold; }
        .badge-y { background: #eff6ff; color: #1d4ed8; padding: 3px 8px; border-radius: 999px; font-size: 11px; font-weight: bold; }
        .badge-n { background: #f1f5f9; color: #64748b; padding: 3px 8px; border-radius: 999px; font-size: 11px; font-weight: bold; }
    </style>
</head>
<body>
<div class="wrap">
    <div class="top-bar">
        <h1>강사 관리 및 등록</h1>
        <a href="<c:url value='/admin/main'/>" class="btn btn-secondary">관리자 메인</a>
    </div>

    <c:if test="${not empty successMsg}">
        <div class="alert-ok"><c:out value="${successMsg}"/></div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert-err"><c:out value="${errorMsg}"/></div>
    </c:if>

    <!-- 강사 등록 폼 -->
    <div class="card">
        <h2>신규 강사 등록</h2>
        <form action="<c:url value='/admin/instructors'/>" method="post">
            <div class="form-grid">
                <div class="form-group">
                    <label for="instructorNm">강사명 *</label>
                    <input type="text" id="instructorNm" name="instructorNm" required placeholder="예: 홍길동" />
                </div>
                <div class="form-group">
                    <label for="specialtyCd">전문분야</label>
                    <select id="specialtyCd" name="specialtyCd">
                        <option value="">선택 안 함</option>
                        <option value="SW">SW개발</option>
                        <option value="SEC">정보보안</option>
                        <option value="AI">인공지능</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="phoneNo">연락처</label>
                    <input type="text" id="phoneNo" name="phoneNo" placeholder="010-0000-0000" />
                </div>
                <div class="form-group">
                    <label for="email">이메일</label>
                    <input type="email" id="email" name="email" placeholder="instructor@dsedu.kr" />
                </div>
                <div class="form-group">
                    <label for="useYn">활동상태</label>
                    <select id="useYn" name="useYn">
                        <option value="Y">활동중 (Y)</option>
                        <option value="N">미활동 (N)</option>
                    </select>
                </div>
                <div class="form-group full">
                    <label for="bio">약력 / 강의 소개</label>
                    <textarea id="bio" name="bio" placeholder="주요 강의 경력 및 소개를 입력하세요."></textarea>
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary">강사 등록</button>
            </div>
        </form>
    </div>

    <!-- 강사 목록 -->
    <div class="card">
        <h2>등록된 강사 목록</h2>
        <form action="<c:url value='/admin/instructors'/>" method="get" class="filter-form">
            <select name="specialtyCd">
                <option value="">전체 분야</option>
                <option value="SW" <c:if test="${specialtyCd eq 'SW'}">selected</c:if>>SW개발</option>
                <option value="SEC" <c:if test="${specialtyCd eq 'SEC'}">selected</c:if>>정보보안</option>
                <option value="AI" <c:if test="${specialtyCd eq 'AI'}">selected</c:if>>인공지능</option>
            </select>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="강사명 또는 이메일 검색" />
            <button type="submit" class="btn btn-primary">검색</button>
            <a href="<c:url value='/admin/instructors'/>" class="btn btn-secondary">초기화</a>
        </form>

        <table class="data-table">
            <thead>
                <tr>
                    <th>번호</th>
                    <th>강사명</th>
                    <th>전문분야</th>
                    <th>연락처</th>
                    <th>이메일</th>
                    <th>상태</th>
                    <th>등록일</th>
                </tr>
            </thead>
            <tbody>
                <c:choose>
                    <c:when test="${not empty instructorList}">
                        <c:forEach var="inst" items="${instructorList}">
                            <tr>
                                <td>${inst.instructorId}</td>
                                <td><strong><c:out value="${inst.instructorNm}"/></strong></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty inst.specialtyNm}">${inst.specialtyNm}</c:when>
                                        <c:otherwise>${inst.specialtyCd}</c:otherwise>
                                    </c:choose>
                                </td>
                                <td><c:out value="${inst.phoneNo}"/></td>
                                <td><c:out value="${inst.email}"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${inst.useYn eq 'Y'}"><span class="badge-y">활동중</span></c:when>
                                        <c:otherwise><span class="badge-n">미활동</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>${inst.regDt}</td>
                            </tr>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <tr>
                            <td colspan="7" style="text-align:center; color:#64748b; padding:24px;">등록된 강사가 없습니다.</td>
                        </tr>
                    </c:otherwise>
                </c:choose>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>