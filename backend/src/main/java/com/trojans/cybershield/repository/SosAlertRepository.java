package com.trojans.cybershield.repository;

import com.trojans.cybershield.model.SosAlert;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SosAlertRepository extends JpaRepository<SosAlert, Long> {
}