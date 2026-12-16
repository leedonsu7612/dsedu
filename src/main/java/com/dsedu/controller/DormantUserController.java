package com.dsedu.controller;

import com.dsedu.mapper.DormantUserMapper;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class DormantUserController {

    private final DormantUserMapper dormantUserMapper;

    @GetMapping("/dormantUserMng")
    public String dormantUserMngPage() {
        return "admin/dormantUserMng";
    }

    @PostMapping("/api/dormant-users/list")
    @ResponseBody
    public Map<String, Object> selectDormantUserList(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

        int page = parseIntOrDefault(param.get("page"), 1);
        int rows = parseIntOrDefault(param.get("rows"), 20);
        int inactiveDays = parseIntOrDefault(param.get("inactiveDays"), 365);

        if (page < 1) page = 1;
        if (rows < 1) rows = 20;
        if (inactiveDays < 1) inactiveDays = 365;

        param.put("inactiveDays", inactiveDays);
        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        Map<String, Object> result = new HashMap<>();
        try {
            int records = dormantUserMapper.selectDormantUserCount(param);
            List list = dormantUserMapper.selectDormantUserPaged(param);
            if (list == null) list = Collections.emptyList();

            int totalPages = (records == 0) ? 0 : (int) Math.ceil((double) records / rows);

            result.put("success", true);
            result.put("page", page);
            result.put("total", totalPages);
            result.put("records", records);
            result.put("rows", list);
        } catch (Exception e) {
            result.put("success", false);
            result.put("page", 1);
            result.put("total", 0);
            result.put("records", 0);
            result.put("rows", Collections.emptyList());
            result.put("message", "휴면계정 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/dormant-users/status")
    @ResponseBody
    public Map<String, Object> updateDormantStatus(
            @RequestBody Map<String, Object> payload,
            HttpSession session) {

        Map<String, Object> result = new HashMap<>();
        if (payload == null) {
            result.put("success", false);
            result.put("message", "요청 데이터가 없습니다.");
            return result;
        }

        Object rawIds = payload.get("userIds");
        List<String> userIds = new ArrayList<>();
        if (rawIds instanceof List<?> list) {
            for (Object item : list) {
                if (item != null && !String.valueOf(item).trim().isEmpty()) {
                    userIds.add(String.valueOf(item).trim());
                }
            }
        }

        String accountStat = payload.get("accountStat") != null
                ? String.valueOf(payload.get("accountStat")).trim()
                : "";

        if (userIds.isEmpty()) {
            result.put("success", false);
            result.put("message", "대상 계정을 선택하세요.");
            return result;
        }
        if (!"DORMANT".equals(accountStat) && !"ACTIVE".equals(accountStat)) {
            result.put("success", false);
            result.put("message", "유효하지 않은 계정 상태입니다.");
            return result;
        }

        String actorId = extractUserId(session.getAttribute("LOGIN_USER"));

        Map<String, Object> param = new HashMap<>();
        param.put("userIds", userIds);
        param.put("accountStat", accountStat);
        param.put("useYn", "DORMANT".equals(accountStat) ? "N" : "Y");
        param.put("updId", actorId);

        try {
            int updated = dormantUserMapper.updateDormantAccountStatus(param);
            result.put("success", true);
            result.put("updatedCount", updated);
            result.put("message", updated + "건의 계정이 '" + accountStat + "' 상태로 변경되었습니다.");
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "계정 상태 변경 중 오류가 발생했습니다.");
        }
        return result;
    }

    private int parseIntOrDefault(Object val, int defaultVal) {
        if (val == null) return defaultVal;
        try {
            return Integer.parseInt(String.valueOf(val).trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private String extractUserId(Object loginUser) {
        if (loginUser == null) return "";
        if (loginUser instanceof Map<?, ?> m && m.get("userId") != null) {
            return String.valueOf(m.get("userId")).trim();
        }
        try {
            var getter = loginUser.getClass().getMethod("getUserId");
            Object val = getter.invoke(loginUser);
            return val != null ? String.valueOf(val).trim() : "";
        } catch (Exception ignored) {
            return "";
        }
    }
}