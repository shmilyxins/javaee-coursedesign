package com.course.c202301020241;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class CoursedesignApplication {

    public static void main(String[] args) {
        SpringApplication.run(CoursedesignApplication.class, args);
    }

}
