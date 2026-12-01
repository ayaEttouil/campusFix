package com.campusfix.repository;

import com.campusfix.model.Comment;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CommentRepository extends JpaRepository<Comment, Long> {

    @EntityGraph(attributePaths = "auteur")
    List<Comment> findByTicketIdOrderByDateAsc(Long ticketId);
}
