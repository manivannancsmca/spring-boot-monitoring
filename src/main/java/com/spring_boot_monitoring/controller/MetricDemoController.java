package com.spring_boot_monitoring.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import java.util.concurrent.ConcurrentHashMap;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1")
public class MetricDemoController {

    private final ConcurrentHashMap<String, String> leakSimulator = new ConcurrentHashMap<>();

    @GetMapping("/work")
    public String simulateWork() {
        // Simulates brief CPU calculation spikes
        long target = System.currentTimeMillis() + 50;
        while (System.currentTimeMillis() < target) {
            Math.sin(Math.random());
        }
        return "Work completed successfully...";
    }

    @GetMapping("/allocate")
    public String simulateMemoryAllocation() {
        // Allocates strings to simulate memory consumption
        for (int i = 0; i < 20000; i++) {
            String uuid = UUID.randomUUID().toString();
            leakSimulator.put(uuid, uuid);
        }
        return "Memory allocation block complete. Total map entries: " + leakSimulator.size();
    }
}