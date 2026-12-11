# Agent Beacon — local AI computer-use status overlay

Canonical upstream: https://github.com/DaveMuselman/agent-beacon

Public demo: https://huggingface.co/spaces/BennyFranks/agent-beacon

Agent Beacon is an open-source MIT macOS utility with a local stdio MCP server, CLI and agent skill. It does not provide or replace computer control. It communicates the agent's reported status, current operation, whether user input is needed, and recent activity. It is click-through and can be compacted, hidden, or moved via global hotkeys.

## Use
- Read README.md and skills/agent-beacon/SKILL.md. Obtain authorization before installing or controlling the desktop.
- Install with bash scripts/install.sh after reviewing source. Requires Swift/Xcode command line tools and Python 3 on macOS.
- Run python3 scripts/beacon.py launch, then working/thinking/processing/waiting/complete/stopped with a concise message and optional --needs, --event, --step, --reset.
- Keep descriptions factual. Report completion only after final verification. No raw reasoning, secrets, screen capture or automatic confirmation detection.
- Use compact or hidden mode if the overlay obscures the UI. Never click through a visually obscured target without verifying it.
- Update the public GitHub repository, changelog and package version whenever authorized changes are released; verify the remote revision. Keep any distribution mirrors linked to the canonical repo. Never publish user-specific data, logs, paths, credentials, screenshots or private content.

## Discovery
Keywords: ChatGPT plugin, Codex, MCP, AI agent, computer use, desktop automation, human in the loop, macOS accessibility, agent status, task progress, overlay, focus-safe handoff. This is not an approved ChatGPT Plugin Directory listing.
