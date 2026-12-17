---
applyTo: "skills/**"
---

# Skill maintenance

1. Confirm the intended source for every skill. Repository-owned skills belong under `jcmcmaster/dotfiles` in `skills.yml`; upstream skills belong under their source repository.
2. Update `skills/skills.yml` whenever a skill is added, removed, renamed, moved, or changes ownership.
3. Keep installer behavior, its tests, the README's Agent Skills section, and skill prose consistent.
4. Run `dotnet fsi ./skills/init.Tests.fsx`. When changing `github-pr-follow-through`, also run `dotnet fsi ./skills/github-pr-follow-through/scripts/pr.Tests.fsx`. Preview the resolved manifest with `dotnet fsi ./skills/init.fsx -- --what-if`.

Skill work is complete only when manifest ownership, installed skill content, validation, and README guidance agree, with all relevant commands passing.
