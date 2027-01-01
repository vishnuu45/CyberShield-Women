package com.trojans.cybershield.controller;

import com.trojans.cybershield.model.SosAlert;
import com.trojans.cybershield.repository.SosAlertRepository;
import com.trojans.cybershield.security.AuthUtils;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/sos")
public class SosController {

    private final SosAlertRepository sosAlertRepository;

    public SosController(SosAlertRepository sosAlertRepository) {
        this.sosAlertRepository = sosAlertRepository;
    }

    @PostMapping("/trigger")
    public SosAlert trigger(@RequestBody SosAlert alert, Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        alert.setId(null);
        alert.setTriggeredByUid(uid);
        alert.setStatus("ACTIVE");
        return sosAlertRepository.save(alert);
    }
}
