package com.trojans.cybershield.repository;

import com.trojans.cybershield.model.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UserRepository extends JpaRepository<AppUser, String> {
}