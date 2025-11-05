package com.ubermark;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;

@SpringBootApplication
@ComponentScan(basePackages = "com.ubermark")
public class UbermarkApplication {
    public static void main(String[] args) {
        SpringApplication.run(UbermarkApplication.class, args);
    }
}

