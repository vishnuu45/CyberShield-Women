package com.trojans.cybershield.security;

import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.FirebaseToken;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.stereotype.Service;

/**
 * Validates Firebase ID tokens using the initialized Firebase Admin SDK.
 */
@Service
public class FirebaseTokenVerifierService implements TokenVerifier {

    @Override
    public String verifyTokenAndGetUid(String idToken) {
        if (idToken == null || idToken.isBlank()) {
            throw new BadCredentialsException("Missing Firebase ID token");
        }
        try {
            FirebaseToken decoded = FirebaseAuth.getInstance().verifyIdToken(idToken);
            String uid = decoded.getUid();
            if (uid == null || uid.isBlank()) {
                throw new BadCredentialsException("Firebase token does not contain a UID");
            }
            return uid;
        } catch (BadCredentialsException e) {
            throw e;
        } catch (Exception e) {
            throw new BadCredentialsException("Invalid or expired Firebase ID token", e);
        }
    }
}
