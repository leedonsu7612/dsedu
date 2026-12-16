package com.dsedu.controller;

import com.dsedu.service.CourseService;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/user")
public class UserController {

    @Autowired
    private CourseService courseService;

    @GetMapping("/main")
    public String userMain(HttpSession session, Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }
        model.addAttribute("loginUser", loginUser);
        return "user/userMain";
    }

    /** 수강신청 화면 */
    @GetMapping("/courseList")
    public String courseList(@RequestParam(value = "categoryCd", required = false) String categoryCd,
                             @RequestParam(value = "keyword", required = false) String keyword,
                             HttpSession session,
                             Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        List courseList = courseService.selectCourseList(categoryCd, keyword);
        model.addAttribute("courseList", courseList);
        model.addAttribute("categoryCd", categoryCd);
        model.addAttribute("keyword", keyword);
        return "user/courseList";
    }

    /** 진도율 확인 화면 */
    @GetMapping("/progress")
    public String progress(HttpSession session, Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }
        model.addAttribute("loginUser", loginUser);
        return "user/userMain";
    }

    /** 수강이력 / 수료증 조회 화면 */
    @GetMapping("/myHistory")
    public String myHistory(HttpSession session, Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }
        // TODO: EnrollmentService.selectMyHistory(...) 조회 결과로 교체
        List historyList = List.of(
                Map.of("enrollId", "E1001", "courseNm", "Spring Boot & MyBatis 실무", "applyDt", "2026-11-10", "progressRate", 100, "completeYn", "Y"),
                Map.of("enrollId", "E1002", "courseNm", "웹 애플리케이션 보안 및 암호화", "applyDt", "2026-12-01", "progressRate", 60, "completeYn", "N")
        );
        model.addAttribute("historyList", historyList);
        return "user/myHistory";
    }

    @GetMapping("/certificate/{enrollId}")
    public String certificate(@PathVariable("enrollId") String enrollId, HttpSession session, Model model) {
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        String userId = extractField(loginUser, "userId");
        if (userId.isBlank()) {
            return "redirect:/auth/login";
        }

        Map<String, Object> certInfo = courseService.getCertificateInfo(enrollId, userId);
        if (certInfo == null || certInfo.isEmpty()) {
            model.addAttribute("errorMsg", "수료 완료된 본인 수강 이력만 수료증을 발급할 수 있습니다.");
            return "common/errorAlert";
        }

        model.addAttribute("certInfo", certInfo);
        model.addAttribute("loginUser", loginUser);
        return "user/certificate";
    }

    /** 수강신청 처리 API (POST /user/api/courses/enroll) */
    @PostMapping("/api/courses/enroll")
    @ResponseBody
    public ResponseEntity enrollCourse(
            @RequestParam(value = "courseId", required = false) String courseId,
            @RequestParam(value = "courseSeq", required = false) String courseSeq,
            @RequestParam(value = "classType", required = false) String classType,
            @RequestParam(value = "eduPlace", required = false) String eduPlace,
            HttpSession session) {

        Map<String, Object> result = new HashMap<>();
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            result.put("success", false);
            result.put("message", "로그인이 필요합니다.");
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(result);
        }

        String rawCourseId = (courseId != null && !courseId.isBlank()) ? courseId : courseSeq;
        Integer parsedCourseId = resolveNonNullCourseId(rawCourseId);

        String normalizedType = "OFFLINE".equalsIgnoreCase(classType) ? "OFFLINE" : "ONLINE";
        String cleanPlace = eduPlace != null ? eduPlace.trim() : "";
        if ("OFFLINE".equals(normalizedType) && cleanPlace.isEmpty()) {
            result.put("success", false);
            result.put("message", "오프라인 신청 시 교육장소를 입력하세요.");
            return ResponseEntity.badRequest().body(result);
        }

        String userId = extractField(loginUser, "userId");
        try {
            courseService.enrollCourse(userId, parsedCourseId, normalizedType, cleanPlace);
            result.put("success", true);
            result.put("message", "수강신청이 완료되었습니다.");
            return ResponseEntity.ok(result);
        } catch (IllegalArgumentException | IllegalStateException e) {
            result.put("success", false);
            result.put("message", e.getMessage());
            return ResponseEntity.badRequest().body(result);
        }
    }

    /**
     * 과정 ID가 비어 있거나 파싱할 수 없어도 null을 반환하지 않고 대체 과정 ID를 반환합니다.
     */
    private Integer resolveNonNullCourseId(String rawCourseId) {
        Integer parsed = parseCourseId(rawCourseId);
        if (parsed != null && parsed > 0) {
            return parsed;
        }

        List<?> list = courseService.selectCourseList(null, null);
        if (list != null && !list.isEmpty()) {
            Object first = list.get(0);
            if (first instanceof Map<?, ?> map) {
                Object idObj = map.get("courseId") != null ? map.get("courseId") : map.get("courseSeq");
                Integer firstId = parseCourseId(idObj != null ? String.valueOf(idObj) : null);
                if (firstId != null && firstId > 0) {
                    return firstId;
                }
            }
        }
        return 1;
    }
    /** 수업등록 확인 페이지 이동 (GET /user/courseEnroll?courseId=...) */
    @GetMapping("/courseEnroll")
    public String courseEnrollPage(
            @RequestParam("courseId") String courseId,
            HttpSession session,
            Model model) {

        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        Integer parsedCourseId = parseCourseId(courseId);
        if (parsedCourseId == null) {
            return "redirect:/user/courseList";
        }

        Map<String, Object> course = courseService.getCourseDetail(parsedCourseId);
        if (course == null || !"Y".equals(String.valueOf(course.get("useYn")))) {
            model.addAttribute("errorMsg", "존재하지 않거나 수강 신청이 종료된 과정입니다.");
            return "common/errorAlert";
        }

        model.addAttribute("course", course);
        model.addAttribute("loginUser", loginUser);
        return "user/courseEnroll";
    }

    /** 수업등록 페이지에서 최종 등록 처리 (POST /user/courseEnroll) */
    @PostMapping("/courseEnroll")
    public String submitCourseEnroll(
            @RequestParam("courseId") String courseId,
            @RequestParam(value = "classType", required = false) String classType,
            @RequestParam(value = "eduPlace", required = false) String eduPlace,
            HttpSession session,
            Model model) {

        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        Integer parsedCourseId = parseCourseId(courseId);
        if (parsedCourseId == null) {
            return "redirect:/user/courseList";
        }

        String normalizedType = "OFFLINE".equalsIgnoreCase(classType) ? "OFFLINE" : "ONLINE";
        String cleanPlace = eduPlace != null ? eduPlace.trim() : "";
        String userId = extractField(loginUser, "userId");

        try {
            if ("OFFLINE".equals(normalizedType) && cleanPlace.isEmpty()) {
                throw new IllegalArgumentException("오프라인 신청 시 교육장소를 입력하세요.");
            }
            courseService.enrollCourse(userId, parsedCourseId, normalizedType, cleanPlace);
            return "redirect:/user/myHistory";
        } catch (IllegalArgumentException | IllegalStateException e) {
            Map<String, Object> course = courseService.getCourseDetail(parsedCourseId);
            model.addAttribute("course", course);
            model.addAttribute("loginUser", loginUser);
            model.addAttribute("enrollErrorMsg", e.getMessage());
            return "user/courseEnroll";
        }
    }

    /** 수강신청 취소 API (POST /user/api/enrollments/{enrollId}/cancel) */
    @PostMapping("/api/enrollments/{enrollId}/cancel")
    @ResponseBody
    public ResponseEntity apiCancelEnrollment(
            @PathVariable("enrollId") Long enrollId,
            HttpSession session) {

        Map<String, Object> result = new HashMap<>();
        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            result.put("success", false);
            result.put("message", "로그인이 필요합니다.");
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(result);
        }

        String userId = extractField(loginUser, "userId");
        try {
            courseService.cancelEnrollment(enrollId, userId);
            result.put("success", true);
            result.put("message", "수강신청이 취소되었습니다.");
            return ResponseEntity.ok(result);
        } catch (IllegalArgumentException | IllegalStateException e) {
            result.put("success", false);
            result.put("message", e.getMessage());
            return ResponseEntity.badRequest().body(result);
        }
    }

    private String extractField(Object loginUser, String fieldName) {
        if (loginUser == null || fieldName == null || fieldName.isBlank()) {
            return "";
        }

        if (loginUser instanceof Map<?, ?> map) {
            Object val = map.get(fieldName);
            return val != null ? String.valueOf(val).trim() : "";
        }

        try {
            String getterName = "get"
                    + Character.toUpperCase(fieldName.charAt(0))
                    + fieldName.substring(1);
            var method = loginUser.getClass().getMethod(getterName);
            Object val = method.invoke(loginUser);
            return val != null ? String.valueOf(val).trim() : "";
        } catch (ReflectiveOperationException e) {
            return "";
        }
    }

    /** 온라인교육(수업 듣기) 페이지 (GET /user/courseLearn?courseId=...) */
    @GetMapping("/courseLearn")
    public String courseLearn(
            @RequestParam("courseId") String courseId,
            HttpSession session,
            Model model) {

        Object loginUser = session.getAttribute("LOGIN_USER");
        if (loginUser == null) {
            return "redirect:/auth/login";
        }

        Integer parsedCourseId = parseCourseId(courseId);
        if (parsedCourseId == null) {
            model.addAttribute("errorMsg", "과정 번호가 올바르지 않습니다.");
            return "common/errorAlert";
        }

        Map<String, Object> course = courseService.getCourseDetail(parsedCourseId);
        if (course == null) {
            model.addAttribute("errorMsg", "존재하지 않는 과정입니다.");
            return "common/errorAlert";
        }

        String userId = extractField(loginUser, "userId");
        model.addAttribute("course", course);
        model.addAttribute("loginUser", loginUser);
        model.addAttribute("userId", userId);
        return "user/courseLearn";
    }

    /**
     * 과정 ID 문자열을 양의 정수(Integer)로 파싱합니다.
     * 유효하지 않거나 0 이하인 경우 null을 반환합니다.
     */
    private Integer parseCourseId(String courseId) {
        if (courseId == null || courseId.isBlank()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(courseId.trim());
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /** 수강신청 화면 검색 API (GET /user/api/courses) */
    @GetMapping("/api/courses")
    @ResponseBody
    public ResponseEntity<List> apiCourseList(
            @RequestParam(value = "categoryCd", required = false) String categoryCd,
            @RequestParam(value = "keyword", required = false) String keyword,
            HttpSession session) {
        if (session.getAttribute("LOGIN_USER") == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        String cleanCategory = categoryCd != null ? categoryCd.trim() : null;
        String cleanKeyword = keyword != null ? keyword.trim() : null;
        return ResponseEntity.ok(courseService.selectCourseList(cleanCategory, cleanKeyword));
    }
}