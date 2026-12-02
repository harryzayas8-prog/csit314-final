package edu.msu.hello;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
public class Visit {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private LocalDateTime time = LocalDateTime.now();
    public Long getId() { return id; }
    public LocalDateTime getTime() { return time; }
}
