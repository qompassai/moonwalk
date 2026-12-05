# Patterns — moonwalk

## Debugging Lua

- Headless Neovim nightly with Owner's latest diver config.
- Skill: `~/workspace/skills/moonwalk-debug/SKILL.md`.
- Upstream PRs are hand-adapted (not cherry-picked) — verify behavior,
  don't trust the diff alone.

## Repomap (codebase map for agents)

One-shot generation (no flake wiring in this repo):

```
bloch /path/to/repo --budget 15000 --out .repomap.txt
```

`.repomap.txt` is a derived artifact — gitignore it, never commit it.
Bloch is a standalone binary — no flake wiring: `cargo install` from
the bloch repo, or `~/.cargo/bin/bloch` on primo. Regenerate manually
when the map goes stale.
