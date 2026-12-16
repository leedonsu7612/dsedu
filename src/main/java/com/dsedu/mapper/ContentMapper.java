package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface ContentMapper {

    int selectContentCount(Map<String, Object> param);

    List selectContentPaged(Map<String, Object> param);

    Map<String, Object> selectContentDetail(@Param("cntSeq") Long cntSeq);

    int insertContent(Map<String, Object> param);

    int updateContent(Map<String, Object> param);

    int deleteContents(@Param("cntSeqList") List<Long> cntSeqList);

    List selectContentFiles(@Param("cntSeq") Long cntSeq);

    Map<String, Object> selectContentFileBySeq(@Param("fileSeq") Long fileSeq);

    int insertContentFile(Map<String, Object> param);

    int softDeleteContentFile(@Param("fileSeq") Long fileSeq);
}
