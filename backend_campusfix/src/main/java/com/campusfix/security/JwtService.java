package com.campusfix.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;

@Service
public class JwtService {

    private final SecretKey cle;
    private final long expirationMs;

    public JwtService(JwtProperties properties) {
        String secret = properties.getSecret();
        if (secret == null || secret.isBlank()) {
            throw new IllegalStateException(
                    "La variable d'environnement JWT_SECRET est obligatoire."
            );
        }

        byte[] secretBytes = secret.getBytes(StandardCharsets.UTF_8);
        if (secretBytes.length < 32) {
            throw new IllegalStateException(
                    "JWT_SECRET doit contenir au moins 32 caractères (256 bits) pour HS256."
            );
        }

        if (properties.getExpirationMs() <= 0) {
            throw new IllegalStateException(
                    "JWT_EXPIRATION_MS doit être strictement positif."
            );
        }

        this.cle = Keys.hmacShaKeyFor(secretBytes);
        this.expirationMs = properties.getExpirationMs();
    }

    public String genererToken(CampusFixUserDetails utilisateur) {
        Instant maintenant = Instant.now();
        return Jwts.builder()
                .subject(utilisateur.getUsername())
                .claim("uid", utilisateur.getId())
                .claim("role", utilisateur.getRole().name())
                .claim("nom", utilisateur.getNom())
                .issuedAt(Date.from(maintenant))
                .expiration(Date.from(maintenant.plusMillis(expirationMs)))
                .signWith(cle)
                .compact();
    }

    public String extraireEmail(String token) {
        return extraireClaims(token).getSubject();
    }

    public boolean estValide(String token, UserDetails userDetails) {
        try {
            Claims claims = extraireClaims(token);
            Date expiration = claims.getExpiration();
            return userDetails.isEnabled()
                    && claims.getSubject() != null
                    && claims.getSubject().equals(userDetails.getUsername())
                    && expiration != null
                    && expiration.after(new Date());
        } catch (JwtException | IllegalArgumentException ex) {
            return false;
        }
    }

    private Claims extraireClaims(String token) {
        return Jwts.parser()
                .verifyWith(cle)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public long getExpirationMs() {
        return expirationMs;
    }
}
