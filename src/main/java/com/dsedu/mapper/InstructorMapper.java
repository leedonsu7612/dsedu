package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface InstructorMapper {

    List selectInstructorList(@Param("specialtyCd") String specialtyCd,
                               @Param("keyword") String keyword);

    int insertInstructor(Map<String, Object> param);
}

