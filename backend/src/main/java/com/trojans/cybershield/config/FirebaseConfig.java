package com.trojans.cybershield.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import jakarta.annotation.PostConstruct;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;

import java.io.InputStream;

@Configuration
public class FirebaseConfig {

    private final ResourceLoader resourceLoader;

    @Value("${firebase.service-account.path:classpath:firebase/serviceAccountKey.json}")
    private String serviceAccountPath;

    @Value("${firebase.enabled:true}")
    private boolean firebaseEnabled;

    public FirebaseConfig(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    @PostConstruct
    public void initializeFirebase() {
        if (!firebaseEnabled) {
            return;
        }

        try {
            if (!FirebaseApp.getApps().isEmpty()) {
                return;
            }

            Resource resource = resolveServiceAccountResource();
            if (!resource.exists()) {
                throw new IllegalStateException(
                        "Firebase service account file not found at: " + serviceAccountPath
                                + ". Place serviceAccountKey.json in src/main/resources/firebase/ "
                                + "or configure FIREBASE_SERVICE_ACCOUNT_PATH."
                );
            }

            try (InputStream serviceAccount = resource.getInputStream()) {
                FirebaseOptions options = FirebaseOptions.builder()
                        .setCredentials(GoogleCredentials.fromStream(serviceAccount))
                        .build();
                FirebaseApp.initializeApp(options);
            }
        } catch (Exception e) {
            throw new IllegalStateException("Failed to initialize Firebase Admin SDK", e);
        }
    }

    private Resource resolveServiceAccountResource() {
        Resource resource = resourceLoader.getResource(serviceAccountPath);
        if (!resource.exists() && !serviceAccountPath.contains(":")) {
            Resource fileResource = resourceLoader.getResource("file:" + serviceAccountPath);
            if (fileResource.exists()) {
                return fileResource;
            }
        }
        return resource;
    }
}
