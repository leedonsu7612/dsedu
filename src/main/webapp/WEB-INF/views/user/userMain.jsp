<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>DSEDU - 교육포털 메인</title>
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Malgun Gothic', sans-serif; margin: 0; background: #f4f6f9; color: #1e293b; }

        /* 상단 포털 헤더 */
        .portal-header {
            background: #fff; border-bottom: 1px solid #e2e8f0;
            position: sticky; top: 0; z-index: 200;
        }
        .header-inner {
            max-width: 1280px; margin: 0 auto; height: 68px; padding: 0 24px;
            display: flex; align-items: center; justify-content: space-between; gap: 16px;
        }
        .portal-logo {
            font-size: 22px; font-weight: 800; color: #0284c7; text-decoration: none;
            letter-spacing: -0.5px; white-space: nowrap;
        }
        .portal-logo span { color: #0f172a; font-size: 14px; font-weight: 700; margin-left: 6px; }
        .top-gnb { display: flex; align-items: center; gap: 22px; flex-wrap: wrap; }
        .top-gnb a {
            color: #1e293b; text-decoration: none; font-size: 14px; font-weight: 700;
            padding: 6px 2px; border-bottom: 2px solid transparent;
        }
        .top-gnb a:hover, .top-gnb a.active { color: #0284c7; border-bottom-color: #0284c7; }
        .header-right { display: flex; align-items: center; gap: 10px; }
        .user-chip { font-size: 13px; color: #334155; font-weight: 700; white-space: nowrap; }
        .btn-classroom {
            background: #0284c7; color: #fff; text-decoration: none; font-size: 12px;
            font-weight: 700; padding: 7px 14px; border-radius: 999px; white-space: nowrap;
        }
        .btn-classroom:hover { background: #0369a1; }
        .search-pill {
            display: flex; align-items: center; border: 1px solid #cbd5e1; border-radius: 999px;
            padding: 0 12px; height: 34px; background: #fff;
        }
        .search-pill input {
            border: none; outline: none; font-size: 12px; width: 130px; color: #1e293b;
        }
        .search-pill button {
            border: none; background: none; cursor: pointer; font-size: 13px; color: #475569; padding: 0;
        }

        /* 히어로 배너 */
        .hero-banner {
            background: linear-gradient(120deg, #061433 0%, #0b2559 60%, #091d47 100%);
            color: #fff; padding: 44px 24px;
        }
        .hero-inner {
            max-width: 1280px; margin: 0 auto;
            display: grid; grid-template-columns: 1.25fr 0.75fr; gap: 28px; align-items: center;
        }
        .hero-sub { font-size: 16px; color: #cbd5e1; margin: 0 0 10px 0; }
        .hero-title { font-size: 34px; font-weight: 800; line-height: 1.25; margin: 0 0 18px 0; }
        .hero-actions { display: flex; gap: 10px; flex-wrap: wrap; align-items: center; }
        .btn-hero {
            background: #0284c7; color: #fff; border: none; border-radius: 6px;
            padding: 9px 16px; font-size: 13px; font-weight: 700; cursor: pointer; text-decoration: none;
        }
        .btn-hero-ghost {
            background: rgba(255,255,255,0.12); color: #fff; border: 1px solid rgba(255,255,255,0.28);
            border-radius: 6px; padding: 9px 14px; font-size: 13px; font-weight: 700; cursor: pointer; text-decoration: none;
        }
        .hero-badge-card {
            background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.16);
            border-radius: 12px; padding: 20px; display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px;
            text-align: center;
        }
        .hero-ring {
            border: 1px solid rgba(250, 204, 21, 0.55); border-radius: 999px;
            padding: 14px 8px; background: rgba(15, 23, 42, 0.45);
        }
        .hero-ring strong { display: block; font-size: 14px; color: #fde047; margin-bottom: 4px; }
        .hero-ring span { font-size: 12px; color: #e2e8f0; }

        /* 4단 특징 바 */
        .feature-strip { background: #fff; border-bottom: 1px solid #e2e8f0; }
        .feature-inner {
            max-width: 1280px; margin: 0 auto;
            display: grid; grid-template-columns: repeat(4, 1fr);
        }
        .feature-item {
            padding: 16px 12px; text-align: center; border-right: 1px solid #f1f5f9;
        }
        .feature-item:last-child { border-right: none; }
        .feature-item strong { display: block; font-size: 14px; color: #0f172a; margin-bottom: 3px; }
        .feature-item span { font-size: 12px; color: #64748b; }

        /* 메인 컨텐츠 + 우측 퀵패널 */
        .main-wrap {
            max-width: 1280px; margin: 28px auto 48px; padding: 0 24px;
            display: grid; grid-template-columns: 1fr 220px; gap: 22px; align-items: start;
        }
        .section-card {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 10px;
            padding: 24px; margin-bottom: 22px;
        }
        .section-heading {
            text-align: center; font-size: 24px; font-weight: 800; color: #0f172a; margin: 0 0 22px 0;
        }
        .section-heading span { color: #0284c7; }

        /* 신규 과정 캐러셀 스타일 */
        .showcase-stage {
            display: grid; grid-template-columns: 1fr 1.35fr 1fr; gap: 16px; align-items: center;
        }
        .course-card {
            position: relative; border-radius: 10px; overflow: hidden; min-height: 220px;
            background: #1e293b; color: #fff; display: flex; flex-direction: column; justify-content: flex-end;
            padding: 16px; cursor: pointer; text-decoration: none;
        }
        .course-card.center-card { min-height: 280px; box-shadow: 0 10px 24px rgba(2, 132, 199, 0.18); }
        .course-card img {
            position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; opacity: 0.72;
        }
        .course-card::after {
            content: ""; position: absolute; inset: 0;
            background: linear-gradient(to top, rgba(15, 23, 42, 0.88) 10%, rgba(15, 23, 42, 0.15) 70%);
        }
        .course-card-body { position: relative; z-index: 2; }
        .pill-row { display: flex; gap: 6px; margin-bottom: 6px; }
        .pill-new { background: #f59e0b; color: #fff; font-size: 11px; font-weight: 800; padding: 2px 7px; border-radius: 4px; }
        .pill-hot { background: #ef4444; color: #fff; font-size: 11px; font-weight: 800; padding: 2px 7px; border-radius: 4px; }
        .course-title { font-size: 18px; font-weight: 800; margin: 0 0 4px 0; }
        .course-sub { font-size: 12px; color: #e2e8f0; margin: 0; }
        .carousel-controls {
            display: flex; justify-content: center; align-items: center; gap: 14px; margin-top: 16px;
        }
        .carousel-btn {
            width: 34px; height: 34px; border-radius: 50%; border: 1px solid #cbd5e1;
            background: #fff; color: #334155; font-size: 15px; font-weight: bold; cursor: pointer;
        }
        .carousel-btn:hover { background: #f1f5f9; }

        /* 진도율 확인 요약 & 테이블 */
        .progress-summary { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin-bottom: 16px; }
        .mini-stat { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 12px 14px; }
        .mini-stat small { display: block; font-size: 12px; color: #64748b; }
        .mini-stat strong { font-size: 20px; color: #0f172a; }
        .prog-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .prog-table th, .prog-table td { padding: 10px 12px; border-bottom: 1px solid #e2e8f0; text-align: left; }
        .prog-table th { background: #f8fafc; color: #475569; }
        .bar-bg { width: 110px; height: 8px; background: #e2e8f0; border-radius: 999px; overflow: hidden; display: inline-block; vertical-align: middle; margin-right: 6px; }
        .bar-fill { height: 100%; background: #0284c7; }
        .badge-y { background: #dcfce7; color: #166534; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 700; }
        .badge-n { background: #fef3c7; color: #92400e; padding: 2px 8px; border-radius: 4px; font-size: 11px; font-weight: 700; }
        .btn-go { background: #2563eb; color: #fff; text-decoration: none; padding: 5px 10px; border-radius: 5px; font-size: 12px; font-weight: 700; }

        /* 우측 퀵 패널 */
        .quick-panel { display: flex; flex-direction: column; gap: 10px; position: sticky; top: 84px; }
        .cs-box {
            background: #0284c7; color: #fff; border-radius: 8px; padding: 14px; font-size: 12px; line-height: 1.5;
        }
        .cs-tel { font-size: 18px; font-weight: 800; margin-bottom: 6px; }
        .sns-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
        .sns-btn {
            background: #fff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 12px 6px;
            text-align: center; text-decoration: none; color: #334155; font-size: 11px; font-weight: 700;
        }
        .guide-banner {
            background: #0b192c; color: #fff; border-radius: 8px; padding: 16px 12px; text-align: center;
        }
        .guide-banner strong { display: block; font-size: 13px; margin-bottom: 8px; }
        .guide-banner a {
            display: inline-block; background: #fde047; color: #0f172a; text-decoration: none;
            font-size: 12px; font-weight: 800; padding: 6px 14px; border-radius: 999px;
        }

        @media (max-width: 960px) {
            .hero-inner, .main-wrap, .showcase-stage { grid-template-columns: 1fr; }
            .feature-inner { grid-template-columns: repeat(2, 1fr); }
            .quick-panel { position: static; }
        }
    </style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<header class="portal-header">
    <div class="header-inner">
        <a class="portal-logo" href="${ctx}/user/main">DSEDU<span>교육포털</span></a>

        <nav class="top-gnb">
            <a href="${ctx}/user/videos">수강신청</a>
            <a href="${ctx}/user/videos">동영상 시청</a>
          <!--  <a href="${ctx}/user/leaveHistory">휴무내역</a> -->
            <a href="${ctx}/user/main" class="active">진도율 확인</a>
        </nav>

        <div class="header-right">
            <c:if test="${not empty sessionScope.LOGIN_USER}">
                <span class="user-chip">${sessionScope.LOGIN_USER.userNm}님</span>
            </c:if>
            <a class="btn-classroom" href="${ctx}/user/videos">나의강의실</a>
            <form class="search-pill" action="${ctx}/user/videos" method="get">
                <input type="text" name="keyword" placeholder="과정 검색" />
                <button type="submit" aria-label="검색">🔍</button>
            </form>
        </div>
    </div>
</header>

<section class="hero-banner">
    <div class="hero-inner">
        <div>
            <p class="hero-sub">실무 역량 강화 &amp; 중간 퀴즈 기반 인터랙티브 학습</p>
            <h1 class="hero-title">대한민국 NO.1 온라인 교육 플랫폼<br/>DSEDU 학습센터</h1>
            <div class="hero-actions">
                <a class="btn-hero" href="${ctx}/user/videos">강의 둘러보기</a>
                <a class="btn-hero-ghost" href="#progressSection">내 진도율 확인</a>
                <a class="btn-hero-ghost" href="${ctx}/auth/logout">로그아웃</a>
            </div>
        </div>
        <div class="hero-badge-card">
            <div class="hero-ring">
                <strong>HTML 씬 학습</strong>
                <span>단계별 콘텐츠</span>
            </div>
            <div class="hero-ring">
                <strong>중간 퀴즈</strong>
                <span>통과 후 진행</span>
            </div>
            <div class="hero-ring">
                <strong>진도 자동저장</strong>
                <span>이어보기 지원</span>
            </div>
        </div>
    </div>
</section>

<div class="feature-strip">
    <div class="feature-inner">
        <div class="feature-item">
            <strong>체계적인 커리큘럼</strong>
            <span>HTML 씬 기반 학습</span>
        </div>
        <div class="feature-item">
            <strong>100% 온라인 수강</strong>
            <span>언제 어디서나 접속</span>
        </div>
        <div class="feature-item">
            <strong>구간별 퀴즈 확인</strong>
            <span>이해도 즉시 점검</span>
        </div>
        <div class="feature-item">
            <strong>실시간 진도 관리</strong>
            <span>이수 여부 자동 반영</span>
        </div>
    </div>
</div>

<div class="main-wrap">
    <div>
        <!-- 신규 과정 쇼케이스 -->
        <section class="section-card">
            <h2 class="section-heading">이달의 <span>신규 교육 과정</span> OPEN</h2>
            <div id="featuredShowcase" class="showcase-stage"></div>
            <div class="carousel-controls">
                <button type="button" id="btnPrevCourse" class="carousel-btn" aria-label="이전 과정">&lt;</button>
                <span id="courseIndicator" style="font-size:13px; font-weight:700; color:#475569;">1 / 3</span>
                <button type="button" id="btnNextCourse" class="carousel-btn" aria-label="다음 과정">&gt;</button>
            </div>
        </section>

        <!-- 진도율 확인 섹션 -->
        <section id="progressSection" class="section-card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px; flex-wrap:wrap; gap:8px;">
                <h2 style="margin:0; font-size:18px; font-weight:800;">진도율 확인</h2>
                <button type="button" id="btnRefreshMainProgress" class="btn-hero" style="padding:6px 12px; font-size:12px;">진도율 새로고침</button>
            </div>

            <div class="progress-summary">
                <div class="mini-stat">
                    <small>평균 진도율</small>
                    <strong id="mainAvgRate">0%</strong>
                </div>
                <div class="mini-stat">
                    <small>수강 중 과정</small>
                    <strong id="mainIngCnt">0건</strong>
                </div>
                <div class="mini-stat">
                    <small>이수 완료 과정</small>
                    <strong id="mainDoneCnt">0건</strong>
                </div>
            </div>

            <div style="overflow-x:auto;">
                <table class="prog-table">
                    <thead>
                        <tr>
                            <th>과정명</th>
                            <th>최근 위치</th>
                            <th>진도율</th>
                            <th>이수 상태</th>
                            <th>학습</th>
                        </tr>
                    </thead>
                    <tbody id="mainProgressBody">
                        <tr><td colspan="5" style="text-align:center; color:#64748b; padding:20px;">진도 정보를 불러오는 중입니다...</td></tr>
                    </tbody>
                </table>
            </div>
        </section>
    </div>

    <!-- 우측 퀵 패널 -->
    <aside class="quick-panel">
        <div class="cs-box">
            <div class="cs-tel">학습지원센터</div>
            <div>운영시간 09:00 ~ 18:00<br/>점심시간 12:00 ~ 13:30<br/>(토·일요일, 공휴일 휴무)</div>
        </div>
        <div class="sns-grid">
            <a class="sns-btn" href="${ctx}/user/videos">강의목록</a>
          <!--  <a class="sns-btn" href="${ctx}/user/leaveHistory">휴무내역</a> -->
            <a class="sns-btn" href="#progressSection">진도율</a>
            <a class="sns-btn" href="${ctx}/auth/logout">로그아웃</a>
        </div>
        <!--
        <div class="guide-banner">
            <strong>처음이신가요?</strong>
            <a href="${ctx}/user/videos">수강 안내</a>
        </div>
        -->
    </aside>
</div>

<script>
$(function() {
    const ctx = '${ctx}';

    function esc(s) {
        return $('<div>').text(s == null ? '' : String(s)).html();
    }

    function resolveMenuUrl(rawUrl) {
        const url = String(rawUrl || '').trim();
        if (!url) return '#';
        if (url.startsWith('#')) return url;
        if (url.startsWith('http://') || url.startsWith('https://')) return url;
        if (url.startsWith('/')) {
            if (ctx && !url.startsWith(ctx + '/')) {
                return ctx + url;
            }
            return url;
        }
        return (ctx ? ctx + '/' : '') + url;
    }

    function isSafeHref(href) {
        const lower = String(href || '').trim().toLowerCase();
        return lower.startsWith('/') || lower.startsWith('#') || lower.startsWith('http://') || lower.startsWith('https://');
    }

    function loadCmsMenus() {
        const currentPath = window.location.pathname;

        // 상단 GNB 메뉴 자동 반영 (MENU_AREA = TOP)
        $.get(ctx + '/api/cms/menus', { menuArea: 'TOP' }, function(res) {
            if (!res || !res.success || !Array.isArray(res.menus) || res.menus.length === 0) {
                return;
            }
            const html = res.menus.map(function(m) {
                const href = resolveMenuUrl(m.menuUrl);
                if (!isSafeHref(href)) return '';
                const isActive = href.startsWith('/') && currentPath === href;
                const targetAttr = (m.targetYn === 'Y') ? ' target="_blank" rel="noopener noreferrer"' : '';
                return '<a href="' + esc(href) + '"' + targetAttr + (isActive ? ' class="active"' : '') + '>' + esc(m.menuNm) + '</a>';
            }).filter(Boolean).join('');

            if (html) {
                $('.top-gnb').html(html);
            }
        }, 'json');

        // 퀵패널 메뉴 자동 반영 (MENU_AREA = QUICK)
        $.get(ctx + '/api/cms/menus', { menuArea: 'QUICK' }, function(res) {
            if (!res || !res.success || !Array.isArray(res.menus) || res.menus.length === 0) {
                return;
            }
            const html = res.menus.map(function(m) {
                const href = resolveMenuUrl(m.menuUrl);
                if (!isSafeHref(href)) return '';
                const targetAttr = (m.targetYn === 'Y') ? ' target="_blank" rel="noopener noreferrer"' : '';
                return '<a class="sns-btn" href="' + esc(href) + '"' + targetAttr + '>' + esc(m.menuNm) + '</a>';
            }).filter(Boolean).join('');

            if (html) {
                $('.sns-grid').html(html);
            }
        }, 'json');
    }

    // 신규 과정 카드 데이터 (추후 /user/api/videos/list 결과로 대체 가능)
    const featuredCourses = [
        {
            vidSeq: 1,
            title: '웹 보안 & 권한 제어',
            sub: 'RBAC · 세션 검증 실습',
            badges: ['NEW'],
            thumb: 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=800&q=60'
        },
        {
            vidSeq: 2,
            title: '콘텐츠 스트리밍 & 퀴즈 엔진',
            sub: 'HTML 씬 · 중간 퀴즈 게이트',
            badges: ['NEW', 'HOT'],
            thumb: 'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=800&q=60'
        },
        {
            vidSeq: 3,
            title: '근태 · 휴무 프로세스 이해',
            sub: '연차/반차 신청 · 이력 관리',
            badges: ['NEW'],
            thumb: 'https://images.unsplash.com/photo-1522071820081-009f0129c71c?auto=format&fit=crop&w=800&q=60'
        }
    ];

    let centerIdx = 1;

    function renderShowcase() {
        const len = featuredCourses.length;
        const left = featuredCourses[(centerIdx - 1 + len) % len];
        const center = featuredCourses[centerIdx % len];
        const right = featuredCourses[(centerIdx + 1) % len];

        function makeCard(item, isCenter) {
            const badgeHtml = (item.badges || []).map(function(b) {
                return b === 'HOT'
                    ? '<span class="pill-hot">HOT</span>'
                    : '<span class="pill-new">NEW</span>';
            }).join('');

            return '<a class="course-card ' + (isCenter ? 'center-card' : '') + '" href="' + ctx + '/user/videos/' + encodeURIComponent(item.vidSeq) + '">'
                + '<img src="' + esc(item.thumb) + '" alt="' + esc(item.title) + '" />'
                + '<div class="course-card-body">'
                + '<div class="pill-row">' + badgeHtml + '</div>'
                + '<h3 class="course-title">' + esc(item.title) + '</h3>'
                + '<p class="course-sub">' + esc(item.sub) + '</p>'
                + '</div></a>';
        }

        $('#featuredShowcase').html(makeCard(left, false) + makeCard(center, true) + makeCard(right, false));
        $('#courseIndicator').text(((centerIdx % len) + 1) + ' / ' + len);
    }

    $('#btnPrevCourse').on('click', function() {
        centerIdx = (centerIdx - 1 + featuredCourses.length) % featuredCourses.length;
        renderShowcase();
    });

    $('#btnNextCourse').on('click', function() {
        centerIdx = (centerIdx + 1) % featuredCourses.length;
        renderShowcase();
    });

    function loadMainProgress() {
        $.ajax({
            url: ctx + '/user/api/videos/list',
            type: 'POST',
            contentType: 'application/json; charset=UTF-8',
            data: JSON.stringify({ page: 1, rows: 15 }),
            dataType: 'json',
            success: function(res) {
                const $tbody = $('#mainProgressBody');
                if (!res || !res.success || !Array.isArray(res.rows) || res.rows.length === 0) {
                    $tbody.html('<tr><td colspan="5" style="text-align:center; color:#64748b; padding:20px;">등록된 학습 과정이 없습니다.</td></tr>');
                    return;
                }

                let sumRate = 0, doneCnt = 0, ingCnt = 0;
                const html = res.rows.map(function(r) {
                    const vidSeq = r.vidSeq;
                    const title = r.vidTitle || ('과정 #' + vidSeq);
                    const posSec = Math.max(0, Number(r.lastPosSec || 0));
                    const rate = Math.min(100, Math.max(0, Number(r.progressRate || 0)));
                    const isDone = (r.completedYn === 'Y');

                    sumRate += rate;
                    if (isDone) doneCnt++; else ingCnt++;

                    return '<tr>'
                        + '<td><strong>' + esc(title) + '</strong></td>'
                        + '<td>' + posSec + '초</td>'
                        + '<td><div class="bar-bg"><div class="bar-fill" style="width:' + rate + '%;"></div></div><strong>' + rate + '%</strong></td>'
                        + '<td><span class="' + (isDone ? 'badge-y' : 'badge-n') + '">' + (isDone ? '이수 완료' : '수강 중') + '</span></td>'
                        + '<td><a class="btn-go" href="' + ctx + '/user/videos/' + encodeURIComponent(vidSeq) + '">학습하기</a></td>'
                        + '</tr>';
                }).join('');

                $tbody.html(html);
                $('#mainAvgRate').text(Math.round(sumRate / res.rows.length) + '%');
                $('#mainDoneCnt').text(doneCnt + '건');
                $('#mainIngCnt').text(ingCnt + '건');
            }
        });
    }

    $('#btnRefreshMainProgress').on('click', loadMainProgress);

    loadCmsMenus();
    renderShowcase();
    loadMainProgress();
});
</script>
</body>
</html>