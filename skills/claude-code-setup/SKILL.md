---
name: claude-code-setup
description: Analyze a Claude Code project and recommend practical hooks, MCP servers, plugins, subagents, and automation. Use when setting up Claude Code, reviewing an existing configuration, or deciding which automations are worth installing.
---

# Claude Code Setup

Use the bundled reference at `skills/claude-automation-recommender/SKILL.md` for the detailed decision process. Inspect the actual project and installed configuration first. Recommend only automations that solve a demonstrated need, explain their maintenance and security tradeoffs, and preserve existing configuration through backups.

For this repository, keep the universal `SKILL.md` contract intact and prefer the repo setup scripts over one-off global edits. When proposing hooks or MCP servers, separate facts verified from local files or current documentation from assumptions that need confirmation.
