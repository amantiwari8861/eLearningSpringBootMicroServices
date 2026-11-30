package in.iamandroid.authservice.security;

import in.iamandroid.authservice.config.JwtConfig;
import in.iamandroid.authservice.dto.LoginResponse;
import in.iamandroid.authservice.dto.UserResponse;
import in.iamandroid.authservice.service.JwtTokenService;
import in.iamandroid.authservice.service.OAuth2AccountService;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClient;
import org.springframework.security.oauth2.client.OAuth2AuthorizedClientService;
import org.springframework.security.oauth2.client.authentication.OAuth2AuthenticationToken;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.authentication.AuthenticationSuccessHandler;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

@Component
@RequiredArgsConstructor
public class OAuth2SuccessHandler implements AuthenticationSuccessHandler {

    private final OAuth2AccountService accountService;
    private final OAuth2AuthorizedClientService authorizedClientService;
    private final OAuthCodeStore codeStore;
    private final JwtTokenService jwtTokenService;
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${lms.app-origin:http://localhost:5173}")
    private String appOrigin;

    @Override
    public void onAuthenticationSuccess(
            HttpServletRequest request,
            HttpServletResponse response,
            Authentication authentication
    ) throws IOException, ServletException {
        OAuth2AuthenticationToken token = (OAuth2AuthenticationToken) authentication;
        String provider = token.getAuthorizedClientRegistrationId();
        OAuth2User principal = token.getPrincipal();
        String email = resolveEmail(provider, token, principal);
        if (email == null || email.isBlank()) {
            response.sendRedirect(appOrigin + "/login?error=oauth_email");
            return;
        }

        UserResponse user;
        try {
            user = accountService.findOrCreate(email, displayName(principal));
        } catch (AccessDeniedException disabled) {
            response.sendRedirect(appOrigin + "/login?error=oauth_disabled");
            return;
        }
        LoginResponse login = new LoginResponse(
                jwtTokenService.issue(user), "Bearer", JwtConfig.TOKEN_TTL_SECONDS, user);
        String code = codeStore.create(login);
        String target = appOrigin + "/auth/callback?code="
                + URLEncoder.encode(code, StandardCharsets.UTF_8)
                + "&provider=" + URLEncoder.encode(provider, StandardCharsets.UTF_8);
        response.sendRedirect(target);
    }

    private String resolveEmail(String provider, OAuth2AuthenticationToken token, OAuth2User principal) {
        if ("google".equals(provider)) {
            Object verified = principal.getAttribute("email_verified");
            boolean trusted = Boolean.TRUE.equals(verified)
                    || "true".equalsIgnoreCase(String.valueOf(verified));
            return trusted ? principal.getAttribute("email") : null;
        }
        if ("facebook".equals(provider)) {
            return principal.getAttribute("email");
        }
        if ("github".equals(provider)) {
            String publicEmail = principal.getAttribute("email");
            if (publicEmail != null && !publicEmail.isBlank()) return publicEmail;
            OAuth2AuthorizedClient client = authorizedClientService.loadAuthorizedClient(provider, token.getName());
            if (client == null || client.getAccessToken() == null) return null;
            HttpHeaders headers = new HttpHeaders();
            headers.setBearerAuth(client.getAccessToken().getTokenValue());
            headers.setAccept(List.of(MediaType.APPLICATION_JSON));
            ResponseEntity<List<Map<String, Object>>> result = restTemplate.exchange(
                    "https://api.github.com/user/emails",
                    HttpMethod.GET,
                    new HttpEntity<>(headers),
                    new ParameterizedTypeReference<>() {});
            List<Map<String, Object>> emails = result.getBody();
            if (emails == null) return null;
            return emails.stream()
                    .filter(entry -> Boolean.TRUE.equals(entry.get("verified")))
                    .sorted((a, b) -> Boolean.compare(
                            Boolean.TRUE.equals(b.get("primary")),
                            Boolean.TRUE.equals(a.get("primary"))))
                    .map(entry -> (String) entry.get("email"))
                    .filter(value -> value != null && !value.isBlank())
                    .findFirst()
                    .orElse(null);
        }
        return null;
    }

    private String displayName(OAuth2User principal) {
        Object name = principal.getAttribute("name");
        if (name == null) name = principal.getAttribute("login");
        return name == null ? null : String.valueOf(name);
    }
}
