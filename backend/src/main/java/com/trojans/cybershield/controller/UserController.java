package com.trojans.cybershield.controller;

import com.trojans.cybershield.model.AppUser;
import com.trojans.cybershield.repository.UserRepository;
import com.trojans.cybershield.security.AuthUtils;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserRepository userRepository;

    public UserController(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @PostMapping("/profile")
    public AppUser saveProfile(@RequestBody AppUser user, Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        user.setFirebaseUid(uid);
        return userRepository.save(user);
    }

    @GetMapping("/profile")
    public AppUser getProfile(Authentication auth) {
        String uid = AuthUtils.requireUid(auth);
        return userRepository.findById(uid).orElse(null);
    }
}
