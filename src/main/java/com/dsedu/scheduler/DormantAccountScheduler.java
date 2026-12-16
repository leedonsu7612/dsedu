package com.dsedu.scheduler;

import com.dsedu.mapper.DormantUserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class DormantAccountScheduler {

    private final DormantUserMapper dormantUserMapper;

    @Value("${dsedu.dormant.inactive-days:365}")
    private int inactiveDays;

    @Value("${dsedu.dormant.enabled:true}")
    private boolean schedulerEnabled;

    /**
     * 매일 새벽 02:00 (Asia/Seoul)에 기준 일수 이상 미접속 계정을 DORMANT로 전환
     */
    @Scheduled(cron = "${dsedu.dormant.cron:0 0 2 * * *}", zone = "Asia/Seoul")
    @Transactional
    public void processDormantAccounts() {
        if (!schedulerEnabled) {
            log.info("[휴면계정 스케줄러] 비활성화 상태(dsedu.dormant.enabled=false)로 건너뜁니다.");
            return;
        }

        int days = Math.max(1, inactiveDays);
        Map<String, Object> param = new HashMap<>();
        param.put("inactiveDays", days);
        param.put("updId", "SYSTEM_BATCH");

        try {
            int updatedCount = dormantUserMapper.batchMarkDormantAccounts(param);
            log.info("[휴면계정 스케줄러] 완료 - 기준일수={}일, 전환건수={}건", days, updatedCount);
        } catch (Exception e) {
            log.error("[휴면계정 스케줄러] 실행 중 오류 발생 - 기준일수={}일", days, e);
            throw e;
        }
    }
}
