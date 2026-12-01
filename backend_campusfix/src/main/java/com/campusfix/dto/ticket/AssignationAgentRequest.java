package com.campusfix.dto.ticket;

import jakarta.validation.constraints.NotNull;

public record AssignationAgentRequest(
        @NotNull(message = "L'identifiant de l'agent est obligatoire")
        Long agentId
) {
}
