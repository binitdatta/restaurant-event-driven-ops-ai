package com.globalbite;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * GlobalBite Ops Platform
 *
 * Event-driven operations platform for a global restaurant chain with 26,000+
 * physical locations across US, Europe, Australia, Middle East, and Africa.
 *
 * Supports: POS, Kiosk, Mobile App, Online, and Partner (food delivery app) channels.
 * Streams order lifecycle events through RabbitMQ topic exchanges.
 */
@SpringBootApplication
@EnableAsync
@EnableScheduling
public class GlobalBiteApplication {
    public static void main(String[] args) {
        SpringApplication.run(GlobalBiteApplication.class, args);
    }
}
