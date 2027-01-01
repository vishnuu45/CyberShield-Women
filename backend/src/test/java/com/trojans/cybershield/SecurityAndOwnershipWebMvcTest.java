package com.trojans.cybershield;

import com.trojans.cybershield.config.SecurityConfig;
import com.trojans.cybershield.controller.*;
import com.trojans.cybershield.model.EvidenceMeta;
import com.trojans.cybershield.model.Incident;
import com.trojans.cybershield.repository.EvidenceMetaRepository;
import com.trojans.cybershield.repository.IncidentRepository;
import com.trojans.cybershield.repository.SosAlertRepository;
import com.trojans.cybershield.repository.UserRepository;
import com.trojans.cybershield.security.TokenVerifier;
import com.trojans.cybershield.service.OcrBridgeService;
import com.trojans.cybershield.service.PhishingCheckService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(controllers = {
        HealthController.class,
        EvidenceController.class,
        IncidentController.class,
        SosController.class,
        UserController.class,
        OcrController.class,
        PhishingController.class
})
@Import(SecurityConfig.class)
class SecurityAndOwnershipWebMvcTest {

    @Autowired
    private MockMvc mockMvc;

    @MockitoBean
    private TokenVerifier tokenVerifier;

    @MockitoBean
    private EvidenceMetaRepository evidenceMetaRepository;

    @MockitoBean
    private IncidentRepository incidentRepository;

    @MockitoBean
    private SosAlertRepository sosAlertRepository;

    @MockitoBean
    private UserRepository userRepository;

    @MockitoBean
    private OcrBridgeService ocrBridgeService;

    @MockitoBean
    private PhishingCheckService phishingCheckService;

    @BeforeEach
    void setupTokens() {
        when(tokenVerifier.verifyTokenAndGetUid("valid-user-a")).thenReturn("uid-user-a");
        when(tokenVerifier.verifyTokenAndGetUid("valid-user-b")).thenReturn("uid-user-b");
        when(tokenVerifier.verifyTokenAndGetUid("invalid-token"))
                .thenThrow(new BadCredentialsException("Invalid token"));
    }

    @Test
    void healthEndpointIsAccessibleWithoutAuth() throws Exception {
        mockMvc.perform(get("/api/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("OK"));
    }

    @Test
    void unauthenticatedRequestsAreRejectedWith401() throws Exception {
        mockMvc.perform(get("/api/incidents/mine")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/evidence/mine")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/evidence/1")).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/users/profile")).andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/incidents")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"category\":\"PHISHING\",\"description\":\"test\"}"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/sos/trigger")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"latitude\":12.9,\"longitude\":79.1}"))
                .andExpect(status().isUnauthorized());
        mockMvc.perform(post("/api/phishing/check")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"url\":\"https://example.com\"}"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void invalidBearerTokenIsRejectedWith401() throws Exception {
        mockMvc.perform(get("/api/evidence/mine")
                        .header("Authorization", "Bearer invalid-token"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void crossUserEvidenceDownloadReturns403Forbidden() throws Exception {
        EvidenceMeta meta = new EvidenceMeta();
        meta.setId(42L);
        meta.setOwnerUid("uid-user-a");
        meta.setFileName("proof.enc");
        meta.setFileType("IMAGE");
        meta.setIvBase64("dGVzdGl2MTIzNDU2Nzg5MA==");
        meta.setEncryptedData("ciphertext".getBytes(StandardCharsets.UTF_8));
        meta.setUploadedAt(LocalDateTime.now());

        when(evidenceMetaRepository.findById(42L)).thenReturn(Optional.of(meta));

        mockMvc.perform(get("/api/evidence/42")
                        .header("Authorization", "Bearer valid-user-b"))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/evidence/42")
                        .header("Authorization", "Bearer valid-user-a"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fileName").value("proof.enc"))
                .andExpect(jsonPath("$.iv").value("dGVzdGl2MTIzNDU2Nzg5MA=="));
    }

    @Test
    void crossUserIncidentFetchReturns403Forbidden() throws Exception {
        Incident incident = new Incident();
        incident.setId(7L);
        incident.setReportedByUid("uid-user-a");
        incident.setCategory("PHISHING");
        incident.setDescription("Suspicious SMS");
        incident.setStatus("OPEN");

        when(incidentRepository.findById(7L)).thenReturn(Optional.of(incident));

        mockMvc.perform(get("/api/incidents/7")
                        .header("Authorization", "Bearer valid-user-b"))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/incidents/7")
                        .header("Authorization", "Bearer valid-user-a"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.reportedByUid").value("uid-user-a"));
    }

    @Test
    void incidentCreateEnforcesAuthenticatedUidAndOpenStatus() throws Exception {
        when(incidentRepository.save(any(Incident.class))).thenAnswer(inv -> {
            Incident saved = inv.getArgument(0);
            saved.setId(101L);
            return saved;
        });

        mockMvc.perform(post("/api/incidents")
                        .header("Authorization", "Bearer valid-user-a")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"reportedByUid\":\"spoofed-uid\",\"status\":\"CLOSED\",\"category\":\"HARASSMENT\",\"description\":\"Test report\",\"latitude\":12.9,\"longitude\":79.1}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.reportedByUid").value("uid-user-a"))
                .andExpect(jsonPath("$.status").value("OPEN"));
    }

    @Test
    void missingEvidenceAndIncidentReturn404() throws Exception {
        when(evidenceMetaRepository.findById(999L)).thenReturn(Optional.empty());
        when(incidentRepository.findById(999L)).thenReturn(Optional.empty());

        mockMvc.perform(get("/api/evidence/999")
                        .header("Authorization", "Bearer valid-user-a"))
                .andExpect(status().isNotFound());

        mockMvc.perform(get("/api/incidents/999")
                        .header("Authorization", "Bearer valid-user-a"))
                .andExpect(status().isNotFound());
    }

    @Test
    void authenticatedEvidenceUploadAndPhishingCheckSucceed() throws Exception {
        when(evidenceMetaRepository.save(any(EvidenceMeta.class))).thenAnswer(inv -> {
            EvidenceMeta meta = inv.getArgument(0);
            meta.setId(55L);
            return meta;
        });
        when(phishingCheckService.analyze("https://example.com"))
                .thenReturn(Map.of("url", "https://example.com", "riskScore", 0, "verdict", "LOW", "reasons", List.of("OK")));

        MockMultipartFile file = new MockMultipartFile("file", "evidence.enc", "application/octet-stream", "encrypted".getBytes(StandardCharsets.UTF_8));
        mockMvc.perform(multipart("/api/evidence")
                        .file(file)
                        .param("iv", "abc123==")
                        .param("fileType", "IMAGE")
                        .header("Authorization", "Bearer valid-user-a"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(55));

        mockMvc.perform(post("/api/phishing/check")
                        .header("Authorization", "Bearer valid-user-a")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"url\":\"https://example.com\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.verdict").value("LOW"));
    }
}
