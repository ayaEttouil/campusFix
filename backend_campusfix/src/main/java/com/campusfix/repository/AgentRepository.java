package com.campusfix.repository;

import com.campusfix.model.Agent;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface AgentRepository extends JpaRepository<Agent, Long> {

    Optional<Agent> findByIdAndActifTrue(Long id);

    List<Agent> findByActifTrueOrderByNomAsc();
}
