---
name: handoff
description: Use when creating a handoff so another agent or session can continue the current work.
argument-hint: "What should the next agent focus on?"
---

# Handoff

1. Create a Markdown file in the user's operating-system temporary directory, not in the workspace. Use a descriptive filename.
2. Tailor the document to the user's argument, if supplied. Capture only what the next agent needs:
   - the goal, decisions, constraints, and current branch or worktree;
   - completed work, evidence, remaining work, and blockers;
   - modified paths, relevant commits, pull requests, issues, and other artifact references;
   - a `Suggested skills` section naming the skills to invoke and why each applies.
3. Link to PRDs, plans, ADRs, diffs, commits, and issues rather than copying their contents. Redact credentials, secrets, tokens, and personal data before writing.
4. Report the saved file path to the user.

The handoff is complete only when the file exists outside the workspace, is specific to the next task, distinguishes completed work from next actions, includes artifact references and suggested skills, and contains no sensitive data or duplicated artifact content.
