package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface AdminCodeMapper {
    int mergeCodeGroup(Map<String, Object> param);

    List selectCodeDetails(@Param("grpCd") String grpCd);

    int mergeCodeDetail(Map<String, Object> param);
}
