package com.campusfix.security;

import com.campusfix.dto.ErreurResponse;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.MediaType;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.web.access.AccessDeniedHandler;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.time.OffsetDateTime;
import java.util.List;

/**
 * Réponse JSON pour les utilisateurs authentifiés sans droits suffisants (403).
 */
@Component
public class RestAccessDeniedHandler implements AccessDeniedHandler {

    private final ObjectMapper objectMapper;

    public RestAccessDeniedHandler(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    @Override
    public void handle(
            HttpServletRequest request,
            HttpServletResponse response,
            AccessDeniedException accessDeniedException
    ) throws IOException {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());

        ErreurResponse corps = new ErreurResponse(
                OffsetDateTime.now().toString(),
                HttpServletResponse.SC_FORBIDDEN,
                "Accès refusé",
                "Vous n'avez pas les droits nécessaires pour accéder à cette ressource.",
                request.getRequestURI(),
                List.of()
        );

        objectMapper.writeValue(response.getWriter(), corps);
    }
}
