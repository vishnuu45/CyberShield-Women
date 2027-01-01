package com.trojans.cybershield.security;

/**
 * Verifies a Firebase ID token and returns the authenticated Firebase UID.
 */
public interface TokenVerifier {
    String verifyTokenAndGetUid(String idToken);
}
