package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface OrgDeptMapper {

    List selectOrgDeptList(
            @Param("keyword") String keyword,
            @Param("useYn") String useYn
    );

    int insertOrgDept(Map<String, Object> param);

    int updateOrgDept(Map<String, Object> param);
}
