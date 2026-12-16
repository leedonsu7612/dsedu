package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import java.util.List;
import java.util.Map;

@Mapper
public interface CourseEnrollMapper {
    int countOpenCourses(Map<String, Object> param);
    List selectOpenCourses(Map<String, Object> param);

    int countMyEnroll(Map<String, Object> param);
    List selectMyEnroll(Map<String, Object> param);

    int countDuplicateEnroll(Map<String, Object> param);
    int insertEnroll(Map<String, Object> param);
    int cancelEnroll(Map<String, Object> param);
}
