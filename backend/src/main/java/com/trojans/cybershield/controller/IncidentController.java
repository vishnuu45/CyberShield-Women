package com.trojans.cybershield.controller;

import com.trojans.cybershield.model.Incident;
import com.trojans.cybershield.repository.IncidentRepository;
import com.trojans.cybershield.security.AuthUtils;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Objects;

@RestController
@RequestMapping("/api/incidents")
public class IncidentController {

    private final IncidentRepository incidentRepository;

    public IncidentController(IncidentRepository incidentRepository) {
        this.incidentRepository = incidentRepository;
    }

    @PostMapping
    public Incident create(@RequestBody Incident incident, Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        incident.setId(null);
        incident.setReportedByUid(uid);
        incident.setStatus("OPEN");
        return incidentRepository.save(incident);
    }

    @GetMapping("/mine")
    public List<Incident> mine(Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        return incidentRepository.findByReportedByUid(uid);
    }

    @GetMapping("/{id}")
    public Incident getById(@PathVariable Long id, Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        Incident incident = incidentRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Incident not found"));

        if (!Objects.equals(incident.getReportedByUid(), uid)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You do not have permission to access this incident"
            );
        }
        return incident;
    }
}
