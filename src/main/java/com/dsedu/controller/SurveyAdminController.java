package com.dsedu.controller;

import com.dsedu.mapper.SurveyMapper;
import jakarta.servlet.http.HttpSession;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@Controller
@RequestMapping("/admin")
@RequiredArgsConstructor
public class SurveyAdminController {

    private final SurveyMapper surveyMapper;

    @GetMapping("/surveyMng")
    public String surveyMngPage() {
        return "admin/surveyMng";
    }

    @PostMapping("/api/surveys/list")
    @ResponseBody
    public Map<String, Object> selectSurveyList(@RequestBody(required = false) Map<String, Object> reqBody) {
        Map<String, Object> param = (reqBody != null) ? new HashMap<>(reqBody) : new HashMap<>();

        int page = parseIntOrDefault(param.get("page"), 1);
        int rows = parseIntOrDefault(param.get("rows"), 15);
        if (page < 1) page = 1;
        if (rows < 1) rows = 15;

        param.put("offset", (page - 1) * rows);
        param.put("limit", rows);

        Map<String, Object> result = new HashMap<>();
        try {
            int records = surveyMapper.selectSurveyCount(param);
            List list = surveyMapper.selectSurveyPaged(param);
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
            result.put("message", "만족도조사 목록 조회 중 오류가 발생했습니다.");
        }
        return result;
    }

    @PostMapping("/api/surveys/save")
    @ResponseBody
    public Map<String, Object> saveSurvey(@RequestBody Map<String, Object> payload, HttpSession session) {
        Map<String, Object> param = (payload != null) ? new HashMap<>(payload) : new HashMap<>();
        Object loginUser = session.getAttribute("LOGIN_USER");
        String actorId = extractUserId(loginUser);
        if (!actorId.isBlank()) {
            param.putIfAbsent("regId", actorId);
            param.put("updId", actorId);
        }

        Object seq = param.get("surveySeq");
        boolean isUpdate = seq != null && !String.valueOf(seq).trim().isEmpty();

        if (isUpdate) {
            surveyMapper.updateSurvey(param);
        } else {
            param.putIfAbsent("useYn", "Y");
            surveyMapper.insertSurvey(param);
        }
        return Map.of("success", true, "message", "만족도조사가 저장되었습니다.");
    }

    @PostMapping("/api/surveys/delete")
    @ResponseBody
    public Map<String, Object> deleteSurvey(@RequestBody Map<String, Object> payload) {
        Object seq = (payload != null) ? payload.get("surveySeq") : null;
        if (seq == null || String.valueOf(seq).trim().isEmpty()) {
            return Map.of("success", false, "message", "삭제할 조사번호가 없습니다.");
        }
        surveyMapper.deleteSurveyQuestionsBySurveySeq(seq);
        int deleted = surveyMapper.deleteSurvey(seq);
        return Map.of("success", deleted > 0, "message", deleted > 0 ? "삭제되었습니다." : "대상 데이터가 없습니다.");
    }

    @GetMapping("/api/surveys/{surveySeq}/questions")
    @ResponseBody
    public Map<String, Object> selectSurveyQuestions(@PathVariable("surveySeq") Long surveySeq) {
        List list = surveyMapper.selectSurveyQuestions(surveySeq);
        if (list == null) list = Collections.emptyList();
        return Map.of("success", true, "list", list);
    }

    @PostMapping("/api/surveys/{surveySeq}/questions")
    @ResponseBody
    public Map<String, Object> insertSurveyQuestion(
            @PathVariable("surveySeq") Long surveySeq,
            @RequestBody Map<String, Object> payload) {
        Map<String, Object> param = (payload != null) ? new HashMap<>(payload) : new HashMap<>();
        param.put("surveySeq", surveySeq);
        param.putIfAbsent("questionType", "SCALE_5");
        param.putIfAbsent("requiredYn", "Y");
        param.putIfAbsent("sortOrd", 1);
        surveyMapper.insertSurveyQuestion(param);
        return Map.of("success", true, "message", "문항이 추가되었습니다.");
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