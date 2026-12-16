package com.dsedu.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface MealPlanMapper {

    int selectMealPlanCount(Map<String, Object> param);

    List selectMealPlanPaged(Map<String, Object> param);

    List selectMealPlanAll(Map<String, Object> param);

    Map<String, Object> selectMealPlanDetail(@Param("mealSeq") Long mealSeq);

    int insertMealPlan(Map<String, Object> param);

    int updateMealPlan(Map<String, Object> param);

    int deleteMealPlans(@Param("mealSeqList") List<Long> mealSeqList);
}
