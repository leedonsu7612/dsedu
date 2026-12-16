package com.dsedu.service;

import com.dsedu.mapper.AccessLogMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AccessLogService {

    private final AccessLogMapper accessLogMapper;

    public void saveAccessLog(Map<String, Object> param) {
        if (param == null) {
            return;
        }
        accessLogMapper.insertAccessLogHist(param);
    }

    public List selectAccessLogList(Map<String, Object> param) {
        Map<String, Object> searchParam = (param != null) ? new HashMap<>(param) : new HashMap<>();
        List list = accessLogMapper.selectAccessLogList(searchParam);
        return (list != null) ? list : Collections.emptyList();
    }
}
