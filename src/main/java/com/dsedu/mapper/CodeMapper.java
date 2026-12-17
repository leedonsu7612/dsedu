package com.dsedu.mapper;

import com.dsedu.domain.CodeDtlVO;
import com.dsedu.domain.CodeGrpVO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface CodeMapper {

    /** 코드 그룹(마스터) 목록 조회 */
    List selectCodeGroupList(@Param("keyword") String keyword);

    /** 코드 그룹 등록 */
    int insertCodeGroup(Map<String, Object> param);

    /** 코드 그룹 수정 */
    int updateCodeGroup(Map<String, Object> param);

    /** 코드 상세 목록 조회 */
    List selectCodeDetailList(@Param("grpCd") String grpCd);

    /** 코드 상세 등록 */
    int insertCodeDetail(Map<String, Object> param);

    /** 코드 상세 수정 */
    int updateCodeDetail(Map<String, Object> param);

    List<CodeGrpVO> selectCodeGroups();

    List<CodeDtlVO> selectCodeDetails(@Param("grpCd") String grpCd);

    int mergeCodeDetail(CodeDtlVO dtlVO);

    int mergeCodeGroup(Map<String, Object> param);


    int mergeCodeDetail(Map<String, Object> param);

    int countCodeDetailsByGrpCd(@Param("grpCd") String grpCd);

    int deleteCodeGroup(@Param("grpCd") String grpCd);

    int deleteCodeDetail(Map<String, Object> param);

}
