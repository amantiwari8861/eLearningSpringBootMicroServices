package in.iamandroid.authservice.controller;

import in.iamandroid.authservice.dto.LoginRequest;
import in.iamandroid.authservice.dto.LoginResponse;
import in.iamandroid.authservice.dto.OAuthExchangeRequest;
import in.iamandroid.authservice.dto.RegisterRequest;
import in.iamandroid.authservice.dto.UserResponse;
import in.iamandroid.authservice.security.OAuthCodeStore;
import in.iamandroid.authservice.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final OAuthCodeStore oauthCodeStore;

    @PostMapping("/register")
    public ResponseEntity<UserResponse> register(@Valid @RequestBody RegisterRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(authService.register(request));
    }

    @PostMapping("/login")
    public LoginResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @PostMapping("/oauth/exchange")
    public LoginResponse exchange(@Valid @RequestBody OAuthExchangeRequest request) {
        return oauthCodeStore.consume(request.code());
    }

    @GetMapping("/me")
    public UserResponse me(@AuthenticationPrincipal Jwt jwt) {
        return authService.getCurrentUser(jwt.getClaimAsString("email"));
    }
}
