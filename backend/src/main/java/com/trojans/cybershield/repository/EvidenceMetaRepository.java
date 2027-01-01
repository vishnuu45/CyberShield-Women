package com.trojans.cybershield.repository;

import com.trojans.cybershield.model.EvidenceMeta;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface EvidenceMetaRepository extends JpaRepository<EvidenceMeta, Long> {
    List<EvidenceMeta> findByOwnerUid(String uid);
}