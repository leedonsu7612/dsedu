package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;

import java.util.List;
import java.util.Map;

@Mapper
public interface DormantUserMapper {

    int selectDormantUserCount(Map<String, Object> param);

    List selectDormantUserPaged(Map<String, Object> param);

    int updateDormantAccountStatus(Map<String, Object> param);

    int batchMarkDormantAccounts(Map<String, Object> param);
}
