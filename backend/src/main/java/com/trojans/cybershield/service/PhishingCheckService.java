package com.trojans.cybershield.service;

import org.springframework.stereotype.Service;
import java.net.URI;
import java.util.*;

@Service
public class PhishingCheckService {

    private static final List<String> SENSITIVE_BRANDS = List.of(
        "paypal", "google", "facebook", "instagram", "whatsapp", "amazon",
        "netflix", "sbi", "hdfc", "icici", "irctc", "aadhaar", "netbanking"
    );

    private static final List<String> SUSPICIOUS_TLDS = List.of(
        ".xyz", ".tk", ".ml", ".ga", ".cf", ".gq", ".top", ".click", ".loan"
    );

    private static final List<String> URL_SHORTENERS = List.of(
        "bit.ly", "tinyurl.com", "t.co", "goo.gl", "is.gd", "cutt.ly"
    );

    private static final List<String> SUSPICIOUS_KEYWORDS = List.of(
        "login", "verify", "secure", "update", "confirm", "suspend",
        "unlock", "reward", "claim", "urgent", "password", "billing"
    );

    // Separate from phishing detection entirely — a purely informational
    // content-category note, never affects riskScore or verdict.
    private static final List<String> GAMBLING_KEYWORDS = List.of(
        "bet", "casino", "poker", "rummy", "satta", "parimatch", "dafabet",
        "lottery-play", "teenpatti"
    );

    public Map<String, Object> analyze(String url) {
        List<String> reasons = new ArrayList<>();
        int riskScore = 0;

        String original = url.trim();
        String lower = original.toLowerCase();

        boolean explicitlyHttp = lower.startsWith("http://");
        boolean hasScheme = lower.startsWith("http://") || lower.startsWith("https://");
        String toParse = hasScheme ? lower : "https://" + lower;

        URI uri;
        String host;
        try {
            uri = URI.create(toParse);
            host = uri.getHost() == null ? "" : uri.getHost();
        } catch (Exception e) {
            reasons.add("Malformed URL");
            return result(original, 100, "HIGH", reasons, null);
        }

        if (host.isEmpty()) {
            reasons.add("Could not parse a valid domain from this URL");
            return result(original, 100, "HIGH", reasons, null);
        }

        if (host.matches("^(\\d{1,3}\\.){3}\\d{1,3}$")) {
            riskScore += 30;
            reasons.add("Uses a raw IP address instead of a domain name");
        }

        for (String tld : SUSPICIOUS_TLDS) {
            if (host.endsWith(tld)) {
                riskScore += 20;
                reasons.add("Uses a high-risk top-level domain (" + tld + ")");
                break;
            }
        }

        for (String shortener : URL_SHORTENERS) {
            if (host.contains(shortener)) {
                riskScore += 15;
                reasons.add("Uses a URL shortening service that hides the real destination");
                break;
            }
        }

        for (String brand : SENSITIVE_BRANDS) {
            if (host.contains(brand) && !isOfficialDomain(host, brand)) {
                riskScore += 35;
                reasons.add("Impersonates the brand '" + brand + "' using a look-alike domain");
                break;
            }
        }

        int dotCount = host.length() - host.replace(".", "").length();
        if (dotCount >= 4) {
            riskScore += 15;
            reasons.add("Unusually high number of subdomains");
        }

        if (toParse.contains("@")) {
            riskScore += 25;
            reasons.add("Contains an '@' symbol, which can mask the true destination");
        }

        long hyphens = host.chars().filter(c -> c == '-').count();
        if (hyphens >= 3) {
            riskScore += 10;
            reasons.add("Domain contains an unusually high number of hyphens");
        }

        if (explicitlyHttp) {
            riskScore += 10;
            reasons.add("Does not use HTTPS encryption");
        }

        if (original.length() > 75) {
            riskScore += 10;
            reasons.add("Unusually long URL, which can be used to hide the real destination");
        }

        String pathAndQuery = (uri.getPath() == null ? "" : uri.getPath())
                + (uri.getQuery() == null ? "" : "?" + uri.getQuery());
        String pathLower = pathAndQuery.toLowerCase();
        int keywordHits = 0;
        List<String> matchedKeywords = new ArrayList<>();
        for (String kw : SUSPICIOUS_KEYWORDS) {
            if (pathLower.contains(kw)) {
                keywordHits++;
                matchedKeywords.add(kw);
            }
        }
        if (keywordHits >= 2) {
            riskScore += 15;
            reasons.add("Contains multiple suspicious keywords in the URL (" + String.join(", ", matchedKeywords) + ")");
        }

        riskScore = Math.min(riskScore, 100);
        String verdict = riskScore >= 60 ? "HIGH" : riskScore >= 30 ? "MEDIUM" : "LOW";

        if (reasons.isEmpty()) {
            reasons.add("No suspicious patterns detected by the rule engine");
        }

        // Informational only — never mixed into the phishing score above
        String contentCategory = null;
        for (String gk : GAMBLING_KEYWORDS) {
            if (host.contains(gk)) {
                contentCategory = "This domain appears related to online gambling/betting. "
                        + "This is a content-category note, separate from the phishing risk score above.";
                break;
            }
        }

        return result(original, riskScore, verdict, reasons, contentCategory);
    }

    private boolean isOfficialDomain(String host, String brand) {
        return host.equals(brand + ".com") || host.endsWith("." + brand + ".com")
            || host.equals(brand + ".co.in") || host.endsWith("." + brand + ".co.in")
            || host.equals(brand + ".in");
    }

    private Map<String, Object> result(String url, int score, String verdict, List<String> reasons, String contentCategory) {
        Map<String, Object> res = new HashMap<>();
        res.put("url", url);
        res.put("riskScore", score);
        res.put("verdict", verdict);
        res.put("reasons", reasons);
        res.put("contentCategory", contentCategory);
        return res;
    }
}