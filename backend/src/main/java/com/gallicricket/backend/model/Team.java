package com.gallicricket.backend.model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "teams")
public class Team {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false)
    private String name;

    private String shortCode;
    private String themeColor;

    @OneToMany(cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    @JoinColumn(name = "team_id")
    private List<Player> players = new ArrayList<>();

    public Team() {}

    public static Builder builder() {
        return new Builder();
    }

    public static class Builder {
        private final Team team = new Team();

        public Builder name(String name) { team.name = name; return this; }
        public Builder shortCode(String shortCode) { team.shortCode = shortCode; return this; }
        public Builder themeColor(String themeColor) { team.themeColor = themeColor; return this; }
        public Builder players(List<Player> players) { team.players = players != null ? players : new ArrayList<>(); return this; }
        public Team build() { return team; }
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getShortCode() { return shortCode; }
    public void setShortCode(String shortCode) { this.shortCode = shortCode; }

    public String getThemeColor() { return themeColor; }
    public void setThemeColor(String themeColor) { this.themeColor = themeColor; }

    public List<Player> getPlayers() { return players; }
    public void setPlayers(List<Player> players) { this.players = players != null ? players : new ArrayList<>(); }
}
