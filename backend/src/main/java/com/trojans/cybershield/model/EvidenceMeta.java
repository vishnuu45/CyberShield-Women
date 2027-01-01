package com.trojans.cybershield.model;

import jakarta.persistence.*;
import lombok.Data;
import java.time.LocalDateTime;

@Entity
@Table(name = "evidence_meta")
@Data
public class EvidenceMeta {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String ownerUid;
    private String fileName;
    private String fileType;
    private Boolean encrypted = true;
    private String ivBase64;
    private String extractedText;

    @Lob
    @Column(columnDefinition = "LONGBLOB")
    private byte[] encryptedData;

    private LocalDateTime uploadedAt = LocalDateTime.now();
}