package com.trojans.cybershield.model;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Entity
@Table(name = "incidents")
@Data
public class Incident {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String reportedByUid;
    private String category;

    @Column(length = 2000)
    private String description;

    private Double latitude;
    private Double longitude;
    private String status;
    private LocalDateTime createdAt = LocalDateTime.now();
}