package com.trojans.cybershield.controller;

import com.trojans.cybershield.service.PhishingCheckService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@RestController
@RequestMapping("/api/phishing")
public class PhishingController {

    private final PhishingCheckService phishingCheckService;

    public PhishingController(PhishingCheckService phishingCheckService) {
        this.phishingCheckService = phishingCheckService;
    }

    @PostMapping("/check")
    public Map<String, Object> check(@RequestBody Map<String, String> body) {
        String url = body != null ? body.get("url") : null;
        if (url == null || url.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "URL is required");
        }
        return phishingCheckService.analyze(url);
    }
}
