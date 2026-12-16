package com.dsedu.controller;

import com.dsedu.domain.CodeDtlVO;
import com.dsedu.domain.CodeGrpVO;
import com.dsedu.domain.MenuVO;
import com.dsedu.domain.UserVO;
import com.dsedu.mapper.*;
import com.dsedu.security.Aes256Util;
import com.dsedu.service.AccessLogService;
import com.dsedu.service.InstructorService;
import com.dsedu.service.MenuAdminService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    // AdminController 내 주입 추가:
     private final UserMapper userMapper;
     private final Aes256Util aes256Util;

    private final MenuMapper menuMapper;
    private final CodeMapper codeMapper;
    private final CourseMapper courseMapper;

    private final InstructorService instructorService;

    private final MenuAdminService menuAdminService;

    private final AccessLogService accessLogService;

    private final AccessLogMapper accessLogMapper;

    @GetMapping("/dashboard")
    public String dashboard() {
        return "admin/dashboard";
    }

    @GetMapping("/main")
    public String adminMain(HttpSession session, Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }
        return "admin/main";
    }


    @GetMapping("/api/stats")
    @ResponseBody
    public Map<String, Object> getDashboardStats() {
        return Map.of(
            "categoryStats", courseMapper.selectCategoryEnrollStats(),
            "monthlyStats", courseMapper.selectMonthlyCompStats()
        );
    }

    @GetMapping("/menuMng")
    public String menuMng() {
        return "admin/menuMng";
    }

    @GetMapping("/api/menus")
    @ResponseBody
    public List<MenuVO> getMenuList(@RequestParam(required = false) String roleCd) {
        return menuMapper.selectMenuWithAuth(roleCd == null ? "ADMIN" : roleCd);
    }

    @PostMapping("/api/menus/save")
    @ResponseBody
    public Map<String, Object> saveMenuAndAuth(@RequestBody MenuVO menuVO) {
        menuMapper.mergeMenu(menuVO);
        if (menuVO.getRoleCd() != null) {
            menuMapper.mergeRoleMenu(menuVO);
        }
        return Map.of("success", true);
    }

    @GetMapping("/codeMng")
    public String codeMng() {
        return "admin/codeMng";
    }

    @GetMapping("/api/code/groups")
    @ResponseBody
    public List<CodeGrpVO> getCodeGroups() {
        return codeMapper.selectCodeGroups();
    }

    @GetMapping("/api/code/details")
    @ResponseBody
    public List<CodeDtlVO> getCodeDetails(@RequestParam String grpCd) {
        return codeMapper.selectCodeDetails(grpCd);
    }

    @PostMapping("/api/code/details/save")
    @ResponseBody
    public Map<String, Object> saveCodeDetail(@RequestBody CodeDtlVO dtlVO) {
        codeMapper.mergeCodeDetail(dtlVO);
        return Map.of("success", true);
    }

    /** 관리자/회원 관리 화면 */
    @GetMapping("/userMng")
    public String userMng() {
        return "admin/userMng";
    }

    /** 목록 조회 (이메일/연락처 AES-256 복호화 반환) */
    @GetMapping("/api/users")
    @ResponseBody
    public List<UserVO> getUserList(UserVO searchVO) {
        List<UserVO> list = userMapper.selectUserList(searchVO);
        for (UserVO u : list) {
            u.setEmail(aes256Util.decrypt(u.getEmailEnc()));
            u.setPhone(aes256Util.decrypt(u.getPhoneEnc()));
            u.setAddrDtl(aes256Util.decrypt(u.getAddrDtlEnc()));
        }
        return list;
    }

    /** 신규 등록 */
    @PostMapping("/api/users/insert")
    @ResponseBody
    public Map<String, Object> insertAdminUser(@RequestBody UserVO userVO) {
        if (userMapper.selectUserById(userVO.getUserId()) != null) {
            return Map.of("success", false, "message", "이미 존재하는 아이디입니다.");
        }
        if (userVO.getUserPw() == null || userVO.getUserPw().isBlank()) {
            return Map.of("success", false, "message", "비밀번호를 입력하세요.");
        }

        userVO.setUserPw(aes256Util.encrypt(userVO.getUserPw()));
        userVO.setEmailEnc(aes256Util.encrypt(userVO.getEmail()));
        userVO.setPhoneEnc(aes256Util.encrypt(userVO.getPhone()));
        userVO.setSnsType("LOCAL");
        userVO.setAddrDtlEnc(aes256Util.encrypt(userVO.getAddrDtl()));

        userMapper.insertUser(userVO);
        return Map.of("success", true, "message", "등록되었습니다.");
    }

    /** 정보 수정 (비밀번호 입력 시에만 재암호화 변경) */
    @PostMapping("/api/users/update")
    @ResponseBody
    public Map<String, Object> updateAdminUser(@RequestBody UserVO userVO) {
        if (userVO.getUserPw() != null && !userVO.getUserPw().isBlank()) {
            userVO.setUserPw(aes256Util.encrypt(userVO.getUserPw()));
        } else {
            userVO.setUserPw(null);
        }
        userVO.setEmailEnc(aes256Util.encrypt(userVO.getEmail()));
        userVO.setPhoneEnc(aes256Util.encrypt(userVO.getPhone()));
        userVO.setAddrDtlEnc(aes256Util.encrypt(userVO.getAddrDtl()));
        userMapper.updateUser(userVO);
        return Map.of("success", true, "message", "수정되었습니다.");
    }

    /** 계정 삭제 (본인 계정 삭제 방지) */
    @PostMapping("/api/users/delete/{userId}")
    @ResponseBody
    public Map<String, Object> deleteAdminUser(@PathVariable String userId, HttpSession session) {
        UserVO loginUser = (UserVO) session.getAttribute("LOGIN_USER");
        if (loginUser != null && loginUser.getUserId().equals(userId)) {
            return Map.of("success", false, "message", "현재 로그인한 본인 계정은 삭제할 수 없습니다.");
        }
        userMapper.deleteUser(userId);
        return Map.of("success", true, "message", "삭제되었습니다.");
    }
    /** 회원가입 화면 이동 */
    @GetMapping("/register")
    public String registerPage() {
        return "auth/register";
    }

    /** 아이디 중복 확인 */
    @GetMapping("/checkId")
    @ResponseBody
    public Map<String, Object> checkUserId(@RequestParam String userId) {
        if (userId == null || userId.trim().isEmpty()) {
            return Map.of("available", false, "message", "아이디를 입력하세요.");
        }
        boolean exists = (userMapper.selectUserById(userId.trim()) != null);
        if (exists) {
            return Map.of("available", false, "message", "이미 사용 중인 아이디입니다.");
        }
        return Map.of("available", true, "message", "사용 가능한 아이디입니다.");
    }

    /** 회원가입 처리 (비밀번호, 이메일, 연락처 AES-256 암호화 저장) */
    @PostMapping("/registerProc")
    @ResponseBody
    public Map<String, Object> registerProc(@RequestBody UserVO userVO) {
        if (userVO.getUserId() == null || userVO.getUserId().trim().isEmpty()) {
            return Map.of("success", false, "message", "아이디를 입력하세요.");
        }
        if (userVO.getUserPw() == null || userVO.getUserPw().length() < 4) {
            return Map.of("success", false, "message", "비밀번호는 4자 이상 입력하세요.");
        }
        if (userVO.getUserNm() == null || userVO.getUserNm().trim().isEmpty()) {
            return Map.of("success", false, "message", "성명을 입력하세요.");
        }
        if (userMapper.selectUserById(userVO.getUserId().trim()) != null) {
            return Map.of("success", false, "message", "이미 가입된 아이디입니다.");
        }

        userVO.setUserId(userVO.getUserId().trim());
        userVO.setUserNm(userVO.getUserNm().trim());
        userVO.setUserPw(aes256Util.encrypt(userVO.getUserPw()));
        userVO.setEmailEnc(aes256Util.encrypt(userVO.getEmail()));
        userVO.setPhoneEnc(aes256Util.encrypt(userVO.getPhone()));
        userVO.setAddrDtlEnc(aes256Util.encrypt(userVO.getAddrDtl()));
        userVO.setRoleCd("USER");
        userVO.setSnsType("LOCAL");
        userVO.setUseYn("Y");

        userMapper.insertUser(userVO);
        return Map.of("success", true, "message", "회원가입이 완료되었습니다. 로그인해 주세요.");
    }

    /** 관리자 강사 관리 및 등록 화면 (GET /admin/instructors) */
    @GetMapping("/instructors")
    public String instructorPage(
            @RequestParam(value = "specialtyCd", required = false) String specialtyCd,
            @RequestParam(value = "keyword", required = false) String keyword,
            HttpSession session,
            Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        model.addAttribute("instructorList", instructorService.selectInstructorList(specialtyCd, keyword));
        model.addAttribute("specialtyCd", specialtyCd);
        model.addAttribute("keyword", keyword);
        return "admin/instructorList";
    }

    /** 관리자 강사 등록 처리 (POST /admin/instructors) */
    @PostMapping("/instructors")
    public String registerInstructor(
            @RequestParam("instructorNm") String instructorNm,
            @RequestParam(value = "phoneNo", required = false) String phoneNo,
            @RequestParam(value = "email", required = false) String email,
            @RequestParam(value = "specialtyCd", required = false) String specialtyCd,
            @RequestParam(value = "bio", required = false) String bio,
            @RequestParam(value = "useYn", required = false, defaultValue = "Y") String useYn,
            HttpSession session,
            RedirectAttributes redirectAttributes) {

        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        String regUserId = extractField(loginUser, "userId");
        try {
            instructorService.insertInstructor(instructorNm, phoneNo, email, specialtyCd, bio, useYn, regUserId);
            redirectAttributes.addFlashAttribute("successMsg", "강사가 등록되었습니다.");
        } catch (IllegalArgumentException | IllegalStateException e) {
            redirectAttributes.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/admin/instructors";
    }

    /**
     * 세션에 저장된 사용자 객체(Map 또는 VO/DTO/Entity)에서 지정한 필드 값을 문자열로 추출합니다.
     * 값이 없거나 접근할 수 없는 경우 빈 문자열("")을 반환합니다.
     */
    private String extractField(Object loginUser, String fieldName) {
        if (loginUser == null || fieldName == null || fieldName.isBlank()) {
            return "";
        }

        String targetField = fieldName.trim();

        if (loginUser instanceof Map<?, ?> map) {
            Object val = map.get(targetField);
            return val != null ? String.valueOf(val).trim() : "";
        }

        String capitalized = Character.toUpperCase(targetField.charAt(0)) + targetField.substring(1);

        // 1. 표준 getter (예: getUserId) 시도
        try {
            var getter = loginUser.getClass().getMethod("get" + capitalized);
            Object val = getter.invoke(loginUser);
            if (val != null) {
                return String.valueOf(val).trim();
            }
        } catch (ReflectiveOperationException ignored) {
        }

        // 2. boolean/Boolean isXxx getter 시도
        try {
            var isGetter = loginUser.getClass().getMethod("is" + capitalized);
            Object val = isGetter.invoke(loginUser);
            if (val != null) {
                return String.valueOf(val).trim();
            }
        } catch (ReflectiveOperationException ignored) {
        }

        // 3. getter가 없는 필드 직접 접근 시도
        try {
            var field = loginUser.getClass().getDeclaredField(targetField);
            field.setAccessible(true);
            Object val = field.get(loginUser);
            if (val != null) {
                return String.valueOf(val).trim();
            }
        } catch (ReflectiveOperationException ignored) {
        }

        return "";
    }

    /** 시스템관리자(admin) 세션 생성 (POST /admin/session/init-admin) */
    @PostMapping("/session/init-admin")
    @ResponseBody
    public Map<String, Object> initAdminSession(HttpSession session) {
        Map<String, Object> adminUser = new HashMap<>();
        adminUser.put("userId", "admin");
        adminUser.put("userNm", "시스템관리자");
        adminUser.put("roleCd", "ADMIN");

        session.setAttribute("LOGIN_USER", adminUser);

        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("message", "시스템관리자 (admin) 세션이 생성되었습니다.");
        result.put("userId", "admin");
        result.put("userNm", "시스템관리자");
        result.put("roleCd", "ADMIN");
        result.put("sessionId", session.getId());
        result.put("maxInactiveInterval", session.getMaxInactiveInterval());
        return result;
    }

    /** 시스템관리자(admin) 세션 삭제/초기화 (POST /admin/session/clear) */
    @PostMapping("/session/clear")
    @ResponseBody
    public Map<String, Object> clearAdminSession(HttpSession session) {
        session.removeAttribute("LOGIN_USER");
        session.invalidate();

        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("message", "세션이 초기화되었습니다.");
        result.put("loginUser", null);
        return result;
    }

    @PostMapping("/api/menus/delete")
    @ResponseBody
    public Map<String, Object> deleteMenu(
            @RequestBody Map<String, Object> payload,
            HttpSession session) {

        Map<String, Object> result = new HashMap<>();

        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            result.put("success", false);
            result.put("message", "로그인이 필요합니다.");
            return result;
        }

        String menuId = payload != null && payload.get("menuId") != null
                ? String.valueOf(payload.get("menuId")).trim()
                : "";
        String roleCd = payload != null && payload.get("roleCd") != null
                ? String.valueOf(payload.get("roleCd")).trim()
                : "";



        if (menuId.isEmpty()) {
            result.put("success", false);
            result.put("message", "삭제할 메뉴ID가 없습니다.");
            return result;
        }

        try {
            Map<String, Object> param = new HashMap<>();
            param.put("menuId", menuId);
            param.put("roleCd", roleCd);

            // 1. 역할별 메뉴 권한 삭제 (roleCd가 있을 때만 해당 역할 조건으로 삭제하려면 XML 또는 조건 분기 확인)
            menuMapper.deleteRoleMenuAuth(param);

            // 2. 메뉴 마스터 삭제
            int deletedCount = menuMapper.deleteMenu(param);


            if (deletedCount > 0) {
                result.put("success", true);
                result.put("message", "메뉴가 삭제되었습니다.");
            } else {
                result.put("success", false);
                result.put("message", "삭제할 메뉴 데이터를 찾지 못했습니다.");
            }
        } catch (Exception e) {

            result.put("success", false);
            result.put("message", "메뉴 삭제 중 오류가 발생했습니다.");
        }

        return result;
    }
    @GetMapping("/accessLog")
    public String accessLogPage() {
        return "admin/logHist";
    }

    private boolean hasText(Object val) {
        return val != null && !String.valueOf(val).trim().isEmpty();
    }

    private String extractClientIp(HttpServletRequest request) {
        if (request == null) return "";
        String xff = request.getHeader("X-Forwarded-For");
        if (xff != null && !xff.isBlank()) {
            return xff.split(",")[0].trim();
        }
        String realIp = request.getHeader("X-Real-IP");
        if (realIp != null && !realIp.isBlank()) {
            return realIp.trim();
        }
        return request.getRemoteAddr() != null ? request.getRemoteAddr() : "";
    }

    private int parseIntOrDefault(Object val, int defaultVal) {
        if (val == null) {
            return defaultVal;
        }
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    @PostMapping("/api/logHist/list")
    @ResponseBody
    public Map<String, Object> getAccessLogs(
            @RequestBody(required = false) Map<String, Object> reqBody,
            HttpServletRequest request,
            HttpSession session) {

        Map<String, Object> result = new HashMap<>();
        try {
            Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

            // JSP 키(startDt, endDt, reqUrl, ipAddr)와 컨트롤러/매퍼 키 호환 처리
            if (!hasText(param.get("startDate")) && hasText(param.get("startDt"))) {
                param.put("startDate", param.get("startDt").toString().trim());
            }
            if (!hasText(param.get("endDate")) && hasText(param.get("endDt"))) {
                param.put("endDate", param.get("endDt").toString().trim());
            }
            if (!hasText(param.get("reqUri")) && hasText(param.get("reqUrl"))) {
                param.put("reqUri", param.get("reqUrl").toString().trim());
            }
            if (hasText(param.get("ipAddr"))) {
                param.put("ipAddr", param.get("ipAddr").toString().trim());
            }

            // 1. 접속로그이력 조회 쿼리 실행 전에 먼저 저장
            Object loginUser = session.getAttribute("LOGIN_USER");
            Map<String, Object> accessLogParam = new HashMap<>();
            accessLogParam.put("userId", extractField(loginUser, "userId"));
            accessLogParam.put("userNm", extractField(loginUser, "userNm"));
            accessLogParam.put("roleCd", extractField(loginUser, "roleCd"));
            accessLogParam.put("reqUri", request.getRequestURI());
            accessLogParam.put("httpMethod", request.getMethod());
            accessLogParam.put("clientIp", extractClientIp(request));
            accessLogParam.put("statusCd", 200);
            accessLogParam.put("elapsedMs", 0L);
            accessLogParam.put("errorYn", "N");
            accessLogService.saveAccessLog(accessLogParam);

            // 2. 이후 목록 조회
            int page = parseIntOrDefault(param.get("page"), 1);
            int rows = parseIntOrDefault(param.get("rows"), 20);
            if (page < 1) page = 1;
            if (rows < 1) rows = 20;

            List allList = accessLogMapper.selectAccessLogList(param);
            if (allList == null) {
                allList = Collections.emptyList();
            }

            int records = allList.size();
            int totalPages = (records == 0) ? 0 : (int) Math.ceil((double) records / rows);
            if (totalPages > 0 && page > totalPages) {
                page = totalPages;
            }

            int fromIndex = Math.min((page - 1) * rows, records);
            int toIndex = Math.min(fromIndex + rows, records);
            List pagedRows = allList.subList(fromIndex, toIndex);

            result.put("success", true);
            result.put("rows", pagedRows);
            result.put("data", pagedRows);
            result.put("records", records);
            result.put("totalCount", records);
            result.put("page", page);
            result.put("total", totalPages);
        } catch (Exception e) {
            result.put("success", false);
            result.put("rows", Collections.emptyList());
            result.put("data", Collections.emptyList());
            result.put("records", 0);
            result.put("totalCount", 0);
            result.put("page", 1);
            result.put("total", 0);
            result.put("message", e.getMessage());
        }
        return result;
    }





}
