package com.trojans.cybershield.security;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.server.ResponseStatusException;

/**
 * Shared helper for extracting the verified Firebase UID from Spring Security context.
 */
public final class AuthUtils {

    private AuthUtils() {
    }

    public static String requireUid(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated()) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authentication required");
        }
        Object principal = authentication.getPrincipal();
        if (!(principal instanceof String uid) || uid.isBlank() || "anonymousUser".equals(uid)) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Authenticated user UID missing");
        }
        return uid;
    }
}
