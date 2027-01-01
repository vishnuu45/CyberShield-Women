package com.trojans.cybershield.model;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Entity
@Table(name = "sos_alerts")
@Data
public class SosAlert {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String triggeredByUid;
    private Double latitude;
    private Double longitude;
    private String status;
    private LocalDateTime triggeredAt = LocalDateTime.now();
}