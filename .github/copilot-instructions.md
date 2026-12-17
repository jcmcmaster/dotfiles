# Copilot Instructions

## Repository

Cross-platform dotfiles for NixOS, macOS, Windows, and WSL/Linux. Treat all configuration areas outside `archive/` as active; `archive/` is legacy reference.

Use `README.md` for the current layout, deployment commands, and bootstrap details. Treat the repository's config and scripts as the source of truth when prose and implementation differ.

## Consistency

- When a shared behavior changes, inspect every active platform implementation named in `README.md` and update or intentionally exclude each one. Preserve vi-style navigation, fzf-based directory helpers, Git aliases, Neovim, and Copilot behavior across platforms.

## Delivery

- Work on a focused feature branch; never commit or push to `master`.
- Every change goes through a pull request. The user merges it.
- When opening a PR, pushing a PR branch, or addressing checks or review feedback, invoke the `github-pr-follow-through` skill.
- Report validation for the changed path; do not treat compilation or static checks alone as behavioral proof.

A task is complete only when its requested behavior is implemented, its relevant platform callers are accounted for, the changed path has been exercised, and its review state is clean or explicitly reported as pending user action.
