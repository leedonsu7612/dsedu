package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;

import java.util.List;
import java.util.Map;

@Mapper
public interface AccessLogMapper {

    List selectAccessLogList(Map<String, Object> param);

    List selectAccessLogHistList(Map<String, Object> param);

    int insertAccessLogHist(Map<String, Object> param);

    int selectAccessLogHistCount(Map<String, Object> param);

    List selectAccessLogHistPaged(Map<String, Object> param);
}