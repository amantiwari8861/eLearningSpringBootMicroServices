package in.iamandroid.authservice.service;

import in.iamandroid.authservice.constants.RoleName;
import in.iamandroid.authservice.dto.UserResponse;
import in.iamandroid.authservice.entities.GenericUser;
import in.iamandroid.authservice.entities.Role;
import in.iamandroid.authservice.mapper.UserMapper;
import in.iamandroid.authservice.repository.RoleRepository;
import in.iamandroid.authservice.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Locale;
import java.util.UUID;

@Service
@RequiredArgsConstructor
@Transactional
public class OAuth2AccountService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final UserMapper userMapper;

    public UserResponse findOrCreate(String email, String name) {
        String normalizedEmail = email.trim().toLowerCase(Locale.ROOT);
        return userRepository.findByEmail(normalizedEmail)
                .map(user -> {
                    if (!user.isEnabled()) {
                        throw new AccessDeniedException("This account is disabled.");
                    }
                    return userMapper.toResponse(user);
                })
                .orElseGet(() -> create(normalizedEmail, name));
    }

    private UserResponse create(String email, String name) {
        GenericUser user = new GenericUser();
        user.setEmail(email);
        user.setName(trimName(name));
        // Provider accounts have no local password; store an unusable random hash.
        user.setPasswordHash(passwordEncoder.encode(UUID.randomUUID().toString()));
        user.setEnabled(true);
        user.getRoles().add(getOrCreateTraineeRole());
        return userMapper.toResponse(userRepository.save(user));
    }

    private Role getOrCreateTraineeRole() {
        return roleRepository.findByName(RoleName.ROLE_TRAINEE)
                .orElseGet(() -> {
                    Role role = new Role();
                    role.setName(RoleName.ROLE_TRAINEE);
                    return roleRepository.save(role);
                });
    }

    private String trimName(String name) {
        if (name == null || name.isBlank()) return "LMS Member";
        String trimmed = name.trim();
        return trimmed.length() > 100 ? trimmed.substring(0, 100) : trimmed;
    }
}
