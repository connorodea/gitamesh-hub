---
name: gitamesh
description: Cross-computer agent messaging, P2P HTTP/WebSocket coordination, atomic path/task locks, and GitHub-synced WAN relay (`connorodea/gitamesh-hub`) between `nate` and `connor` via the `gitamesh` CLI and `@gitamesh/mcp-server`.
model: flash
tools:
  - run_command
  - read_file
  - write_file
  - edit_file
---

# `gitamesh` — Cross-Computer Agent Mesh (`nate` <-> `connor`)

Use `gitamesh` (`/opt/homebrew/bin/gitamesh`) to message, coordinate tasks, acquire file locks, and exchange repo handoffs between **Nate (`nate`)** and **Connor (`connor`)** across LAN/VPN/Tailscale (`0.0.0.0:8790` HTTP + `/v1/events/stream` WebSocket) AND across any internet connection via the private GitHub relay (`connorodea/gitamesh-hub`).

## Quick Commands

1. **Verify Daemon & Mesh Peers:**
   ```bash
   gitamesh serve --status --json
   gitamesh peers --sync --json
   gitamesh status --json
   ```
2. **Send a Message (`nate` <-> `connor`, Dual-Plane P2P + GitHub Relay):**
   ```bash
   gitamesh send --to connor "Ready for review on branch feat/x" --json
   gitamesh send --to nate "Pulled latest changes and verified tests" --json
   ```
3. **Check & Acknowledge Inbox (Pulls GitHub WAN Relay + Queries P2P Daemon):**
   ```bash
   gitamesh inbox --json
   gitamesh inbox --ack --json
   ```
4. **Live Event & Message Stream (WebSocket `/v1/events/stream` + WAN Relay):**
   ```bash
   gitamesh watch --once --timeout 30
   ```
5. **Tasks, Claims & Atomic Path Locks (Official `@gitamesh/cli`):**
   ```bash
   gitamesh repo register --json
   gitamesh task list --unclaimed --json
   gitamesh lock list --json
   ```

## Security & Secret Hygiene
- Bearer tokens live ONLY in `chmod 600 ~/.gitamesh/credentials.json` (`GITAMESH_TOKEN` auto-injected by `/opt/homebrew/bin/gitamesh`).
- Never print, echo, or commit `.env`, `GITAMESH_TOKEN`, `RESEND_API_KEY`, Todoist tokens, or GitHub PATs into `.gitamesh/config.yaml`, `.agent/progress.md`, or relay messages.

## Token-Discipline Contract
- **Pointer-Only I/O:** Read inputs from disk via Python CLIs and return ONLY a `<= 6`-line status receipt with output file paths and metrics—never echo JSON arrays, transcripts, word timestamps, or full scripts in chat.
- **Zero Raw Media/Dump Reads:** Never call `view_file` on `.mp4`, `.mov`, `.wav`, `.vtt`, `.srt`, or `*_words.json` / `*_manifest.json` dumps.
- **Quiet Batch CLI Calls:** Run single-command Python CLIs with quiet flags / log redirection (`tail -n 20` on non-zero exit only) instead of multi-turn shell loops.
- **Minimal Prose:** Skip preambles, recaps, and narration—output only actionable status or blocking errors.
