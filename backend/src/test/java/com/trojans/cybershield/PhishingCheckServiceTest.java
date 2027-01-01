package com.trojans.cybershield;

import com.trojans.cybershield.service.PhishingCheckService;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class PhishingCheckServiceTest {

    private final PhishingCheckService service = new PhishingCheckService();

    @Test
    void safeHttpsDomainReturnsLowRisk() {
        Map<String, Object> result = service.analyze("https://www.google.com/search?q=safety");

        assertEquals("LOW", result.get("verdict"));
        assertEquals(0, result.get("riskScore"));
        assertNull(result.get("contentCategory"));
    }

    @Test
    void rawIpWithHttpKeywordsAndLongUrlReturnsHighRisk() {
        Map<String, Object> result = service.analyze(
                "http://192.168.1.55/login/verify/urgent/password/update/confirm/account/security-check"
        );

        assertEquals("HIGH", result.get("verdict"));
        int score = (int) result.get("riskScore");
        assertTrue(score >= 60);
        List<?> reasons = (List<?>) result.get("reasons");
        assertFalse(reasons.isEmpty());
    }

    @Test
    void lookalikeBrandAndSuspiciousTldFlagged() {
        Map<String, Object> result = service.analyze("https://paypal-verify-login.xyz/confirm");

        int score = (int) result.get("riskScore");
        assertTrue(score >= 55);
        assertEquals("MEDIUM", result.get("verdict"));
    }

    @Test
    void gamblingDomainAddsContentCategoryWithoutAlteringPhishingScore() {
        Map<String, Object> result = service.analyze("https://mycasino-example.org");

        assertEquals("LOW", result.get("verdict"));
        assertEquals(0, result.get("riskScore"));
        assertNotNull(result.get("contentCategory"));
    }
}
