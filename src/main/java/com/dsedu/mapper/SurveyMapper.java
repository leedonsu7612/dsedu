package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface SurveyMapper {

    int selectSurveyCount(Map<String, Object> param);

    List selectSurveyPaged(Map<String, Object> param);

    int insertSurvey(Map<String, Object> param);

    int updateSurvey(Map<String, Object> param);

    int deleteSurvey(@Param("surveySeq") Object surveySeq);

    List selectSurveyQuestions(@Param("surveySeq") Long surveySeq);

    int insertSurveyQuestion(Map<String, Object> param);

    int deleteSurveyQuestionsBySurveySeq(@Param("surveySeq") Object surveySeq);
}