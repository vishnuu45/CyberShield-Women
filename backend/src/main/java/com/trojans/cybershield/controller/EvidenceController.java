package com.trojans.cybershield.controller;

import com.trojans.cybershield.model.EvidenceMeta;
import com.trojans.cybershield.repository.EvidenceMetaRepository;
import com.trojans.cybershield.security.AuthUtils;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.IOException;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.Objects;

@RestController
@RequestMapping("/api/evidence")
public class EvidenceController {

    private final EvidenceMetaRepository evidenceMetaRepository;

    public EvidenceController(EvidenceMetaRepository evidenceMetaRepository) {
        this.evidenceMetaRepository = evidenceMetaRepository;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public Map<String, Object> upload(
            @RequestParam("file") MultipartFile file,
            @RequestParam("iv") String iv,
            @RequestParam("fileType") String fileType,
            Authentication auth) throws IOException {

        String uid = AuthUtils.requireUid(auth);

        if (file.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Encrypted evidence file is empty");
        }
        if (iv == null || iv.isBlank()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Initialization vector (iv) is required");
        }

        String originalName = file.getOriginalFilename();
        String safeFileName = (originalName == null || originalName.isBlank()) ? "evidence.enc" : originalName;

        EvidenceMeta meta = new EvidenceMeta();
        meta.setOwnerUid(uid);
        meta.setFileName(safeFileName);
        meta.setFileType(fileType);
        meta.setIvBase64(iv.trim());
        meta.setEncrypted(true);
        meta.setEncryptedData(file.getBytes());

        EvidenceMeta saved = evidenceMetaRepository.save(meta);
        return Map.of(
                "id", saved.getId(),
                "fileName", saved.getFileName() != null ? saved.getFileName() : safeFileName
        );
    }

    @GetMapping("/mine")
    public List<Map<String, Object>> listMine(Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        return evidenceMetaRepository.findByOwnerUid(uid)
                .stream()
                .map(e -> Map.<String, Object>of(
                        "id", e.getId(),
                        "fileName", e.getFileName() != null ? e.getFileName() : "evidence.enc",
                        "fileType", e.getFileType() != null ? e.getFileType() : "UNKNOWN",
                        "uploadedAt", e.getUploadedAt() != null ? e.getUploadedAt().toString() : ""
                ))
                .toList();
    }

    @GetMapping("/{id}")
    public Map<String, Object> download(@PathVariable Long id, Authentication auth) {
        String uid = AuthUtils.requireUid(auth);

        EvidenceMeta meta = evidenceMetaRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Evidence not found"));

        if (!Objects.equals(meta.getOwnerUid(), uid)) {
            throw new ResponseStatusException(
                    HttpStatus.FORBIDDEN,
                    "You do not have permission to access this evidence"
            );
        }

        byte[] bytes = meta.getEncryptedData() != null ? meta.getEncryptedData() : new byte[0];
        return Map.of(
                "id", meta.getId(),
                "fileName", meta.getFileName() != null ? meta.getFileName() : "evidence.enc",
                "fileType", meta.getFileType() != null ? meta.getFileType() : "UNKNOWN",
                "iv", meta.getIvBase64() != null ? meta.getIvBase64() : "",
                "encryptedDataBase64", Base64.getEncoder().encodeToString(bytes)
        );
    }
}
