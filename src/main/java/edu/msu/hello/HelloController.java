package edu.msu.hello;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

@RestController
public class HelloController {
    private final VisitRepository repo;
    private final JdbcTemplate jdbc;

    public HelloController(VisitRepository repo, JdbcTemplate jdbc) {
        this.repo = repo;
        this.jdbc = jdbc;
    }

    @GetMapping("/")
    public String hello() {
        repo.save(new Visit());
        String version = jdbc.queryForObject("SELECT VERSION()", String.class);
        return "Hello World! Connected to MySQL " + version + " | visits: " + repo.count();
    }
}
