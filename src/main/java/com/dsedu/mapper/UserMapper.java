
package com.dsedu.mapper;

import com.dsedu.domain.UserVO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface UserMapper {

    /** 로그인용 사용자 조회 */
    Map<String, Object> selectUserByLoginId(@Param("userId") String userId);

    /** 아이디 중복 체크 */
    int countByUserId(@Param("userId") String userId);

    /** 회원 목록 조회(관리자용) */
    List selectUserList(
            @Param("roleCd") String roleCd,
            @Param("keyword") String keyword
    );

    /** 회원 단건 조회 */
    Map<String, Object> selectUserDetail(@Param("userId") String userId);

    /** 회원 등록 */
    int insertUser(Map<String, Object> param);

    /** 회원 권한·상태 수정(관리자용) */
    int updateUserRoleAndStatus(Map<String, Object> param);

    List<UserVO> selectUserList(UserVO searchVO);

    UserVO selectUserById(@Param("userId") String userId);

    int insertUser(UserVO userVO);

    int updateUser(UserVO userVO);

    int deleteUser(@Param("userId") String userId);


}