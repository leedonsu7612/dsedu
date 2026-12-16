package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface ProgramMapper {

    int selectProgramCount(Map<String, Object> param);

    List selectProgramPaged(Map<String, Object> param);

    Map<String, Object> selectProgramDetail(@Param("progSeq") Long progSeq);

    int insertProgram(Map<String, Object> param);

    int updateProgram(Map<String, Object> param);

    int deletePrograms(@Param("progSeqList") List<Long> progSeqList);

    List selectProgramAll(Map<String, Object> param);

    Map<String, Object> selectProgramByCd(@Param("progCd") String progCd);

}
