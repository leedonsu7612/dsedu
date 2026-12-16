package com.dsedu.domain;

import lombok.Data;

@Data
public class MenuVO {
    private String menuId;
    private String upMenuId;
    private String menuNm;
    private String menuUrl;
    private String menuType;
    private Integer sortOrdr;
    private String useYn;
    private String roleCd;
    private String readYn;
    private String writeYn;
}
