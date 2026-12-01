package com.campusfix.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Configuration globale de la documentation OpenAPI / Swagger UI.
 * Le schéma "bearerAuth" permet de saisir un jeton JWT depuis Swagger UI.
 */
@Configuration
public class OpenApiConfig {

    public static final String SCHEMA_SECURITE_JWT = "bearerAuth";

    @Bean
    public OpenAPI campusFixOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("CampusFix API")
                        .version("1.0.0")
                        .description("""
                                API REST de gestion des demandes de dépannage du campus.
                                Authentification par jeton JWT (Bearer). Les rôles disponibles sont
                                USER, AGENT, ADJOINT et ADMIN.
                                """))
                .components(new Components()
                        .addSecuritySchemes(
                                SCHEMA_SECURITE_JWT,
                                new SecurityScheme()
                                        .name(SCHEMA_SECURITE_JWT)
                                        .type(SecurityScheme.Type.HTTP)
                                        .scheme("bearer")
                                        .bearerFormat("JWT")
                                        .description("""
                                                Jeton JWT obtenu via POST /api/auth/login.
                                                Saisir uniquement le jeton, sans le préfixe "Bearer ".
                                                """)
                        ))
                .addSecurityItem(new SecurityRequirement().addList(SCHEMA_SECURITE_JWT));
    }
}
