package com.dsedu.domain;

import lombok.Data;

@Data
public class EnrollVO {
    private Integer enrollId;
    private Integer courseId;
    private String userId;
    private String userNm;
    private String categoryCd;
    private String categoryNm;
    private String courseNm;
    private String instructor;
    private Integer eduHours;
    private String startDt;
    private String endDt;
    private Integer progressRate;
    private String statusCd;
    private String statusNm;
    private String certNo;
    private String compDtStr;
}
