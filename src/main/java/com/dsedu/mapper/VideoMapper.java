package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface VideoMapper {

    int selectVideoCount(Map<String, Object> param);

    List selectVideoPaged(Map<String, Object> param);

    Map<String, Object> selectVideoDetail(@Param("vidSeq") Long vidSeq);

    int insertVideo(Map<String, Object> param);

    int updateVideo(Map<String, Object> param);

    int deleteVideos(@Param("vidSeqList") List<Long> vidSeqList);

    int selectActiveVideoCount(Map<String, Object> param);

    List selectActiveVideoPaged(Map<String, Object> param);

    Map<String, Object> selectVideoProgress(
            @Param("userId") String userId,
            @Param("vidSeq") Long vidSeq);

    int upsertVideoProgress(Map<String, Object> param);

}
