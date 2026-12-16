package com.dsedu.service;

import com.dsedu.mapper.CourseMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class CourseService {

    private static final DateTimeFormatter KO_DATE_FORMATTER = DateTimeFormatter.ofPattern("yyyy년 MM월 dd일");
    private static final ZoneId SEOUL_ZONE = ZoneId.of("Asia/Seoul");

    private final CourseMapper courseMapper;

    /** 수강신청 화면용 개설 과정 목록 조회 */
    public List selectCourseList(String categoryCd, String keyword) {
        return courseMapper.selectCourseList(categoryCd, keyword);
    }

    /** 과정 단건 조회 (int courseId 기준) */
    public Map<String, Object> getCourseDetail(Integer courseId) {
        if (courseId == null || courseId <= 0) {
            return null;
        }
        return courseMapper.selectCourseDetail(String.valueOf(courseId));
    }

    /** String 파라미터를 받는 오버로드 (필요 시 호환용) */
    public Map<String, Object> getCourseDetail(String courseId) {
        Integer parsedId = parseNullableInt(courseId);
        return getCourseDetail(parsedId);
    }

    /**
     * 수강신청 클릭 시 수업등록 처리 후 온라인교육 진입 가능 상태로 만듦.
     * 이미 수강 이력이 있는 경우 중복 신청 예외 없이 바로 학습 화면 진입을 허용함.
     */
    @Transactional
    public void enrollAndStartStudy(String userId, int courseId) {
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }
        if (courseId <= 0) {
            throw new IllegalArgumentException("과정 번호가 올바르지 않습니다.");
        }

        String cleanUserId = userId.trim();
        Map<String, Object> course = courseMapper.selectCourseDetail(String.valueOf(courseId));
        if (course == null || !"Y".equals(String.valueOf(course.get("useYn")))) {
            throw new IllegalArgumentException("존재하지 않거나 수강 신청이 종료된 과정입니다.");
        }

        int dupCnt = courseMapper.countEnrollment(cleanUserId, String.valueOf(courseId));
        if (dupCnt > 0) {
            return;
        }

        int updated = courseMapper.incrementEnrollCnt(courseId);
        if (updated == 0) {
            throw new IllegalStateException("수강 정원이 마감되었습니다.");
        }

        String defaultType = "OFFLINE".equalsIgnoreCase(String.valueOf(course.get("classType")))
                ? "OFFLINE" : "ONLINE";
        String defaultPlace = "OFFLINE".equals(defaultType) && course.get("eduPlace") != null
                ? String.valueOf(course.get("eduPlace")).trim() : null;

        Map<String, Object> param = new HashMap<>();
        param.put("userId", cleanUserId);
        param.put("courseId", courseId);
        param.put("classType", defaultType);
        param.put("eduPlace", defaultPlace);
        courseMapper.insertEnrollment(param);
    }

    /** 수강신청 처리 (온라인/오프라인 구분 및 오프라인 교육장소 포함) */
    @Transactional
    public void enrollCourse(String userId, int courseId, String classType, String eduPlace) {
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }
        if (courseId <= 0) {
            throw new IllegalArgumentException("과정 번호가 올바르지 않습니다.");
        }

        String cleanUserId = userId.trim();

        Map<String, Object> course = courseMapper.selectCourseDetail(String.valueOf(courseId));
        if (course == null || !"Y".equals(String.valueOf(course.get("useYn")))) {
            throw new IllegalArgumentException("존재하지 않거나 수강 신청이 종료된 과정입니다.");
        }

        String allowedType = course.get("classType") != null
                ? String.valueOf(course.get("classType")).trim().toUpperCase()
                : "ONLINE";
        String requestedType = "OFFLINE".equalsIgnoreCase(classType) ? "OFFLINE" : "ONLINE";

        if ("ONLINE".equals(allowedType) && "OFFLINE".equals(requestedType)) {
            throw new IllegalArgumentException("해당 과정은 온라인 수강만 가능합니다.");
        }
        if ("OFFLINE".equals(allowedType) && "ONLINE".equals(requestedType)) {
            throw new IllegalArgumentException("해당 과정은 오프라인 수강만 가능합니다.");
        }

        String finalPlace = null;
        if ("OFFLINE".equals(requestedType)) {
            String inputPlace = eduPlace != null ? eduPlace.trim() : "";
            String coursePlace = course.get("eduPlace") != null
                    ? String.valueOf(course.get("eduPlace")).trim() : "";
            finalPlace = !inputPlace.isEmpty() ? inputPlace : coursePlace;
            if (finalPlace.isEmpty()) {
                throw new IllegalArgumentException("오프라인 수강 신청 시 교육장소를 입력하세요.");
            }
        }

        int dupCnt = courseMapper.countEnrollment(cleanUserId, String.valueOf(courseId));
        if (dupCnt > 0) {
            throw new IllegalStateException("이미 수강신청한 과정입니다.");
        }

        int updated = courseMapper.incrementEnrollCnt(courseId);
        if (updated == 0) {
            throw new IllegalStateException("수강 정원이 마감되었습니다.");
        }

        Map<String, Object> param = new HashMap<>();
        param.put("userId", cleanUserId);
        param.put("courseId", courseId);
        param.put("classType", requestedType);
        param.put("eduPlace", finalPlace);
        courseMapper.insertEnrollment(param);
    }

    /** 수강신청 처리 (사용여부·중복신청·정원 검증 및 원자적 등록) */
    @Transactional
    public void enrollCourse(String userId, int courseId) {
        enrollCourse(userId, courseId, "ONLINE", null);
    }

    /** 내 수강이력 조회 */
    public List getMyHistory(String userId) {
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }
        return courseMapper.selectMyHistory(userId.trim());
    }

    /** 진도율 저장 및 100% 도달 시 자동 수료 처리 */
    @Transactional
    public Map<String, Object> saveProgressRate(Long enrollId, String userId, int progressRate) {
        if (enrollId == null) {
            throw new IllegalArgumentException("수강 번호가 올바르지 않습니다.");
        }
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }

        int clampedRate = Math.max(0, Math.min(100, progressRate));
        int updated = courseMapper.updateProgressRate(enrollId, userId.trim(), clampedRate);
        if (updated == 0) {
            throw new IllegalArgumentException("본인 수강 이력을 찾을 수 없습니다.");
        }

        Map<String, Object> target = courseMapper.selectCertificateTarget(enrollId, userId.trim());
        Map<String, Object> result = new HashMap<>();
        result.put("enrollId", enrollId);
        result.put("progressRate", target != null ? target.get("progressRate") : clampedRate);
        result.put("completeYn", target != null ? target.get("completeYn") : (clampedRate >= 100 ? "Y" : "N"));
        result.put("completeDt", target != null ? target.get("completeDt") : null);
        return result;
    }

    /** 수료증 출력 대상 검증 및 발급 정보 구성 */
    public Map<String, Object> getVerifiedCertificateInfo(Long enrollId, String userId, String userNm) {
        if (enrollId == null) {
            throw new IllegalArgumentException("수강 번호가 올바르지 않습니다.");
        }
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }

        Map<String, Object> row = courseMapper.selectCertificateTarget(enrollId, userId.trim());
        if (row == null) {
            throw new IllegalStateException("본인의 수강 이력이 아니거나 존재하지 않는 신청 건입니다.");
        }

        String completeYn = String.valueOf(row.get("completeYn"));
        int progressRate = parseIntSafe(row.get("progressRate"));
        if (!"Y".equals(completeYn) && progressRate < 100) {
            throw new IllegalStateException("수료 기준(수료 여부 Y 또는 진도율 100%)을 충족하지 않아 수료증을 출력할 수 없습니다.");
        }

        Map<String, Object> certInfo = new HashMap<>(row);
        certInfo.put("userId", userId.trim());
        certInfo.put("userNm", (userNm != null && !userNm.isBlank()) ? userNm.trim() : userId.trim());
        certInfo.put("certNo", String.format("DSEDU-2026-%06d", enrollId));
        certInfo.put("progressRate", progressRate);
        certInfo.put("completeYn", "Y");
        certInfo.put("issueDateStr", LocalDate.now(SEOUL_ZONE).format(KO_DATE_FORMATTER));
        return certInfo;
    }

    /** 수강신청 취소 (본인 이력 확인, 수료 여부 검증, 이력 삭제 및 정원 복구) */
    @Transactional
    public void cancelEnrollment(Long enrollId, String userId) {
        if (enrollId == null) {
            throw new IllegalArgumentException("수강 번호가 올바르지 않습니다.");
        }
        if (userId == null || userId.isBlank()) {
            throw new IllegalArgumentException("로그인 사용자 정보가 없습니다.");
        }

        String cleanUserId = userId.trim();
        Map<String, Object> enroll = courseMapper.selectEnrollmentForCancel(enrollId, cleanUserId);
        if (enroll == null) {
            throw new IllegalArgumentException("본인 수강 이력을 찾을 수 없거나 이미 취소된 신청입니다.");
        }

        if ("Y".equals(String.valueOf(enroll.get("completeYn")))) {
            throw new IllegalStateException("이미 수료 처리된 과정은 수강취소할 수 없습니다.");
        }

        int deleted = courseMapper.deleteEnrollment(enrollId, cleanUserId);
        if (deleted == 0) {
            throw new IllegalStateException("수강취소 처리 중 오류가 발생했습니다.");
        }

        Integer courseId = parseNullableInt(enroll.get("courseId"));
        if (courseId != null && courseId > 0) {
            courseMapper.decrementEnrollCnt(String.valueOf(courseId));
        }
    }

    private Integer parseNullableInt(Object val) {
        if (val == null) {
            return null;
        }
        if (val instanceof Number num) {
            return num.intValue();
        }
        String str = String.valueOf(val).trim();
        if (str.isEmpty()) {
            return null;
        }
        try {
            return Integer.parseInt(str);
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private int parseIntSafe(Object val) {
        Integer parsed = parseNullableInt(val);
        return parsed != null ? parsed : 0;
    }

    public Map<String, Object> getCertificateInfo(String enrollId, String userId) {
        if (enrollId == null || enrollId.isBlank() || userId == null || userId.isBlank()) {
            return null;
        }

        Map<String, Object> row = courseMapper.selectCertificateByEnrollId(enrollId.trim(), userId.trim());
        if (row == null || row.isEmpty()) {
            return null;
        }

        String completeYn = String.valueOf(row.getOrDefault("completeYn", "N")).trim();
        if (!"Y".equalsIgnoreCase(completeYn)) {
            return null;
        }

        String certNo = String.valueOf(row.getOrDefault("certNo", "")).trim();
        if (certNo.isEmpty() || "null".equalsIgnoreCase(certNo)) {
            certNo = "DSEDU-2026-" + enrollId.trim();
        }

        String issueDateStr = LocalDate.now(SEOUL_ZONE).format(KO_DATE_FORMATTER);

        Map<String, Object> certInfo = new HashMap<>(row);
        certInfo.put("certNo", certNo);
        certInfo.put("issueDateStr", issueDateStr);
        return certInfo;
    }
}