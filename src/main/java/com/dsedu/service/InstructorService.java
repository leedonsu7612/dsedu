package com.dsedu.service;

import com.dsedu.mapper.InstructorMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class InstructorService {

    private static final Map<String, String> SPECIALTY_NAMES = Map.of(
            "SW", "SW개발",
            "SEC", "정보보안",
            "AI", "인공지능"
    );

    private final InstructorMapper instructorMapper;

    public List selectInstructorList(String specialtyCd, String keyword) {
        String cleanSpecialty = (specialtyCd != null && !specialtyCd.isBlank()) ? specialtyCd.trim() : null;
        String cleanKeyword = (keyword != null && !keyword.isBlank()) ? keyword.trim() : null;
        return instructorMapper.selectInstructorList(cleanSpecialty, cleanKeyword);
    }

    @Transactional
    public void insertInstructor(String instructorNm,
                                 String phoneNo,
                                 String email,
                                 String specialtyCd,
                                 String bio,
                                 String useYn,
                                 String regUserId) {
        if (instructorNm == null || instructorNm.isBlank()) {
            throw new IllegalArgumentException("강사명을 입력해 주세요.");
        }

        String cleanSpecialtyCd = (specialtyCd != null && !specialtyCd.isBlank()) ? specialtyCd.trim() : "";
        String cleanSpecialtyNm = SPECIALTY_NAMES.getOrDefault(cleanSpecialtyCd, cleanSpecialtyCd);
        String cleanUseYn = ("N".equalsIgnoreCase(useYn)) ? "N" : "Y";

        Map<String, Object> param = new HashMap<>();
        param.put("instructorNm", instructorNm.trim());
        param.put("phoneNo", phoneNo != null ? phoneNo.trim() : "");
        param.put("email", email != null ? email.trim() : "");
        param.put("specialtyCd", cleanSpecialtyCd);
        param.put("specialtyNm", cleanSpecialtyNm);
        param.put("bio", bio != null ? bio.trim() : "");
        param.put("useYn", cleanUseYn);
        param.put("regUserId", (regUserId != null && !regUserId.isBlank()) ? regUserId.trim() : "admin");

        int inserted = instructorMapper.insertInstructor(param);
        if (inserted == 0) {
            throw new IllegalStateException("강사 등록에 실패했습니다.");
        }
    }
}
