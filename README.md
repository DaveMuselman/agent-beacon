# Agent Beacon — AI computer-use status overlay for macOS

**See what your AI agent is doing without switching applications or interrupting desktop automation.**

[Try the live interactive demo](https://huggingface.co/spaces/BennyFranks/agent-beacon) · [Download source](https://github.com/DaveMuselman/agent-beacon/archive/refs/heads/main.zip) · [Agent instructions](AGENTS.md) · [Changelog](CHANGELOG.md)

**Real-world demonstration:** [Watch the 38-second recording on Hugging Face](https://huggingface.co/spaces/BennyFranks/agent-beacon) or [download the MP4](huggingface/agent-beacon-real-demo.mp4). Actual AI-assisted publication of this project, shortened and cropped for privacy; shows live agent-reported status and automatic hiding at completion.

**Second real-world demonstration — ChatGPT publishing the first demo:** [Watch on Hugging Face](https://huggingface.co/spaces/BennyFranks/agent-beacon) or [download the second MP4](huggingface/agent-beacon-demo-of-demo.mp4). Shows the actual request, privacy review, processing, publication and automatic completion hide. Edited and accelerated for brevity.

A free, open-source AI activity monitor and human-in-the-loop handoff indicator for macOS, ChatGPT, Codex, Desktop Commander and other local MCP agents. Built after real editing automation in Premiere Pro was disrupted by switching apps to check AI progress.

**Working prototype (0.4.0).** A floating, click-through, nonactivating macOS panel shows AI WORKING, AI THINKING, PROCESSING, YOUR INPUT NEEDED, DONE — YOUR TURN, STOPPED, or STATUS UNKNOWN, plus current task, explicit action-needed text, optional step text, and four recent reported operations. It uses no cloud service. No screenshots, keystrokes, or project files are collected by this package.

## Display controls

The centered readout includes recent activity, current task and input-needed text, with a 6% opaque background and outlined translucent lettering. The overlay automatically hides when the agent reports completion; the menu bar remains visible. It returns for the next task unless manually hidden. Use the menu bar to quit entirely.

Control + Option + Shift + B cycles centered translucent readout, expanded, compact and hidden modes. Control + Option + Shift + M moves between four screen corners. The menu-bar item displays the status even when the panel is hidden and offers the same controls if a shortcut conflicts with another app. The floating panel never intercepts mouse clicks or activates itself. Global hotkeys are registered rather than monitoring keyboard input; if registration fails use the menu bar. User-invoked menu interaction may change application focus, so use the keyboard shortcuts while an agent is editing. An overlay can obscure pixels in screen captures; hide or relocate it before visual inspection if necessary. It is advisory, not a mechanism that prevents user interference.

## Installation

Requirements: macOS, Xcode command-line tools (Swift), Python 3. Clone the repository and inspect the source before running the installer:

```sh
git clone https://github.com/DaveMuselman/agent-beacon.git
cd agent-beacon
bash scripts/install.sh
```

The app is installed in ~/Applications/Agent Beacon.app; status is stored at ~/Library/Application Support/Agent Beacon/status.json. No administrator access required. The app is locally ad-hoc signed. The installer does not set login items or change your other apps.

## Use with ChatGPT, Codex, or another local agent

The repository contains an Agent Plugins manifest, a bundled local stdio MCP server and a skill. Follow the official [plugin packaging guide](https://developers.openai.com/plugins/build/plugins) for local installation/marketplace setup. A compatible local executor and explicit user authorization are required. Desktop-only MCP public directory submissions require OpenAI partner approval; this repository is not an approved directory listing.

For Desktop Commander or other authorized local terminal agents, point the agent to skills/agent-beacon/SKILL.md and provide the full path to scripts/beacon.py. Use the following commands from this repository:

    python3 scripts/beacon.py launch
    python3 scripts/beacon.py working "Editing video — applying keyframes" --step "2 of 5"
    python3 scripts/beacon.py thinking "Checking the edit" --needs "No response needed" --event "Applied the keyframes"
    python3 scripts/beacon.py waiting "Confirm the export" --needs "Reply in ChatGPT to approve"
    python3 scripts/beacon.py complete "Ready for you" --event "Verified final framing"
    python3 scripts/beacon.py stopped "Export interrupted"
    python3 scripts/beacon.py get

The bundled MCP server exposes `launch_overlay`, `set_status` and `get_status`. Other MCP clients can configure a stdio server using the following JSON, replacing the placeholder with your installation path:

```json
{"mcpServers":{"agent-beacon":{"command":"python3","args":["/absolute/path/to/agent-beacon/scripts/server.py"]}}}
```

Read [the agent skill](skills/agent-beacon/SKILL.md) for the task lifecycle. Agents must explicitly mark working, waiting, complete or stopped.

## Agent discovery

This project is a local macOS companion for MCP-compatible agents and AI computer-use/desktop-automation workflows, including ChatGPT, Codex, and Desktop Commander. Agents should read [AGENTS.md](AGENTS.md) and [the skill](skills/agent-beacon/SKILL.md) for install and handoff conventions. Search terms: AI task status overlay, human-in-the-loop control, always-on-top activity monitor, agent progress, MCP status indicator.

## Important limitations

This is not a lock or an automatic task monitor. The agent must update its status and respect the handoff. Activity history contains explicit agent-reported milestones, not raw reasoning, ChatGPT interface events or automatically detected tool calls. The overlay does not access the ChatGPT UI or know when a confirmation dialog appears unless the agent reports it. Unknown appears after five minutes without a working update. Green only reflects the agent's explicit report. Switching focus can still interrupt computer control. Multiple simultaneous agents are not coordinated automatically. No Windows support, automatic lifecycle hooks, or interruption detection in this release. Only the original macOS prototype and local smoke tests have been exercised; clean ChatGPT plugin installation is not yet validated.

## Uninstall

Quit Agent Beacon using Activity Monitor, then remove ~/Applications/Agent Beacon.app. Optionally remove ~/Library/Application Support/Agent Beacon (local status only). Remove the plugin from your client's plugin settings if installed.

## Privacy

All status data stays in a local JSON file. The overlay is visible to anyone viewing the screen, so avoid sensitive details. The MCP adapter has no network listener and no access to keyboard, mouse, screen or editing projects.

MIT license. Independent project; not affiliated with OpenAI or Adobe.
