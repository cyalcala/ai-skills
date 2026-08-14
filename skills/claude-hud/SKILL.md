---
name: claude-hud
description: "Real-time HUD showing context usage, tool activity, agent status, and todo progress in the Claude Code terminal statusline. Install as a plugin for live cost/context visibility."
version: 1.0.0
triggers:
  - /claude-hud
  - cost tracking
  - context usage
  - token burn
source: https://github.com/jarrodwatts/claude-hud
type: plugin
---

# Claude HUD

Real-time heads-up display for Claude Code showing context usage, tool activity, agent status, and task progress directly in the terminal statusline.

## What It Shows

- Context window usage (tokens consumed vs available)
- Tool call activity and frequency
- Agent status (running, idle, blocked)
- Todo/task progress tracking
- Cost estimation before actions land

## Install

```bash
claude plugin install claude-hud
```

Or install from the plugin marketplace within Claude Code.

## Why Use It

Without visibility into context consumption and cost, long sessions can silently burn through tokens. Claude HUD surfaces this information in real-time so you can:

- See when context is getting full before compaction hits
- Monitor tool call patterns for efficiency
- Track agent work progress at a glance
- Estimate session cost before it lands

## Note

This is a Claude Code plugin, not a standalone skill. The SKILL.md here serves as documentation and a reference for the plugin's capabilities. The actual functionality requires the plugin to be installed and active in Claude Code.
