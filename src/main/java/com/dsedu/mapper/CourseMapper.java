package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface CourseMapper {

    /** 개설 강좌 목록 조회 (분야·검색어 필터) */
    List selectCourseList(
            @Param("categoryCd") String categoryCd,
            @Param("keyword") String keyword
    );

    /** 관리자용 전체 강좌 목록 조회 (미사용 포함) */
    List selectAllCourseList(
            @Param("categoryCd") String categoryCd,
            @Param("useYn") String useYn,
            @Param("keyword") String keyword
    );

    /** 과정 단건 상세 조회 */
    Map<String, Object> selectCourseDetail(@Param("courseId") String courseId);

    /** 과정 등록 */
    int insertCourse(Map<String, Object> param);

    /** 과정 수정 */
    int updateCourse(Map<String, Object> param);

    /** 과정 사용여부 변경 / 삭제 처리 */
    int updateCourseUseYn(
            @Param("courseId") String courseId,
            @Param("useYn") String useYn
    );

    /** 수강신청 중복 여부 확인 */
    int countEnrollment(
            @Param("userId") String userId,
            @Param("courseId") String courseId
    );

    /** 수강신청 이력 등록 */
 //   int insertEnrollment(Map<String, Object> param);
    int insertEnrollment(@Param("courseId") int courseId, @Param("userId") String userId);


    /** 과정 수강인원 증가 (정원 초과 방지) */
 //   int incrementEnrollCnt(@Param("courseId") String courseId);
    int incrementEnrollCnt(@Param("courseId") int courseId);

    /** 과정 수강인원 감소 (수강 취소 시) */
    int decrementEnrollCnt(@Param("courseId") String courseId);

    /** 내 수강이력 목록 조회 */
    List selectMyHistory(@Param("userId") String userId);

    /** 진도율 업데이트 및 100% 도달 시 수료 처리 */
    int updateProgressRate(
            @Param("enrollId") Long enrollId,
            @Param("userId") String userId,
            @Param("progressRate") int progressRate
    );

    /** 수료증 발급 대상 단건 조회 (본인 및 수료완료 건 확인용) */
    Map<String, Object> selectCertificateTarget(
            @Param("enrollId") Long enrollId,
            @Param("userId") String userId
    );

    List selectCategoryEnrollStats();

    List selectMonthlyCompStats();

    /** 수강취소 대상 단건 조회 (본인 소유 및 수료 여부·과정코드 확인) */
    Map<String, Object> selectEnrollmentForCancel(
            @Param("enrollId") Long enrollId,
            @Param("userId") String userId
    );

    /** 수강신청 이력 삭제 */
    int deleteEnrollment(
            @Param("enrollId") Long enrollId,
            @Param("userId") String userId
    );

    void insertEnrollment(Map<String, Object> param);

    Map<String, Object> selectCertificateByEnrollId(
            @Param("enrollId") String enrollId,
            @Param("userId") String userId
    );
}
