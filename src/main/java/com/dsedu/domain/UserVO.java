package com.dsedu.domain;

import lombok.Data;

@Data
public class UserVO {
    private String userId;
    private String userPw;
    private String userNm;
    private String emailEnc;
    private String email;
    private String phoneEnc;
    private String phone;
    private String zipCode;      // 우편번호
    private String addr;         // 기본주소
    private String addrDtl;      // 상세주소 (평문)
    private String addrDtlEnc;   // 상세주소 (AES-256 암호화)
    private String roleCd;
    private String snsType;
    private String snsId;
    private String useYn;
    private String regDtStr;

    // 검색 조건용
    private String searchRole;
    private String keyword;
}
