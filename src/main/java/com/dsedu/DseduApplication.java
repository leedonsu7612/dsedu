package com.dsedu;

import com.dsedu.domain.UserVO;
import com.dsedu.mapper.UserMapper;
import com.dsedu.security.Aes256Util;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.context.annotation.Bean;

import java.util.Arrays;

@SpringBootApplication
public class DseduApplication extends SpringBootServletInitializer {

    @Override
    protected SpringApplicationBuilder configure(SpringApplicationBuilder builder) {
        return builder.sources(DseduApplication.class);
    }

    public static void main(String[] args) {
        ConfigurableApplicationContext ctx = SpringApplication.run(DseduApplication.class, args);
        String[] activeProfiles = ctx.getEnvironment().getActiveProfiles();
        String[] defaultProfiles = ctx.getEnvironment().getDefaultProfiles();



    }
    /*
    @Bean
    public CommandLineRunner initUsers(UserMapper userMapper, Aes256Util aes256Util) {
        return args -> {
            if (userMapper.selectUserById("admin") == null) {
                UserVO admin = new UserVO();
                admin.setUserId("admin");
                admin.setUserPw(aes256Util.encrypt("dsedu1234"));
                admin.setUserNm("시스템관리자");
                admin.setEmailEnc(aes256Util.encrypt("admin@dsedu.com"));
                admin.setRoleCd("ADMIN");
                admin.setSnsType("LOCAL");
                userMapper.insertUser(admin);
            }
            if (userMapper.selectUserById("user01") == null) {
                UserVO user = new UserVO();
                user.setUserId("user01");
                user.setUserPw(aes256Util.encrypt("dsedu1234"));
                user.setUserNm("홍길동");
                user.setEmailEnc(aes256Util.encrypt("user01@dsedu.com"));
                user.setRoleCd("USER");
                user.setSnsType("LOCAL");
                userMapper.insertUser(user);
            }
        };
    }
    */

}
