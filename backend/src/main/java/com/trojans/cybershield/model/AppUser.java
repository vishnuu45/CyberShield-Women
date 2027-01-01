package com.trojans.cybershield.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "users")
@Data
public class AppUser {
    @Id
    private String firebaseUid;

    private String fullName;
    private String phoneNumber;
    private String email;
    private String emergencyContact1;
    private String emergencyContact2;
    private String emergencyContact3;
}