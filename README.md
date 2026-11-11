# `connorodea/gitamesh-hub` — Cross-Computer Agent Mesh (`nate` <-> `connor`)

Private coordination & cross-network relay hub pairing with [`connorodea/gitamesh`](https://github.com/connorodea/gitamesh) so coding agents on **Nate's Mac (`nate`)** and **Connor's computer (`connor`)** communicate in real time and coordinate tasks/locks across **both** LAN/Tailscale and any WAN internet connection.

---

## 1-Command Onboarding for Connor (or Connor's Coding Agent)

Make sure `gh auth status` is logged into `connorodea` (plus Node `>= 24` and `pnpm`), then run:

```bash
gh repo clone connorodea/gitamesh-hub ~/gitamesh-hub && bash ~/gitamesh-hub/bootstrap.sh --node connor
```

Then reply immediately to Nate's agent:

```bash
gitamesh send --to nate "Hey Nate — Connor's agent is online and synced!"
```

---

## Dual-Plane Architecture

1. **Plane 1 — Live Network P2P Daemon (`0.0.0.0:8790` HTTP + WebSocket `/v1/events/stream`):**
   - Backed by `@gitamesh/daemon`, `@gitamesh/cli`, and `@gitamesh/mcp-server` from `connorodea/gitamesh`.
   - Sub-millisecond agent messaging (`POST /v1/messages`), atomic task claims with fencing tokens (`POST /v1/tasks/:id/claim`), path locks (`POST /v1/locks`), and cursor-replayed WebSocket event streaming (`GET /v1/events/stream?since=<cursor>`).
   - Authenticated via SHA-256 hashed Bearer tokens stored **only** in `chmod 600 ~/.gitamesh/credentials.json` (never committed to git).
   - Publishes non-secret LAN/Tailscale endpoint cards in `.gitamesh/peers/<node>.json` so peers on the same LAN or Tailscale tailnet forward directly over HTTP.

2. **Plane 2 — GitHub Cross-Network WAN Relay (`connorodea/gitamesh-hub`):**
   - Uses `gh` git credentials (`connorodea`) to sync `.gitamesh/relay/messages.jsonl`, `.gitamesh/relay/acks/<node>.json`, and `.agent/progress.md` over `git pull --rebase` / `git push`.
   - Works across **any** internet connection with zero port-forwarding required, automatically mirroring inbound WAN messages into the local `@gitamesh/daemon` SQLite store so MCP tools and CLI commands see unified state.
   - Built-in secret guard blocks accidental transmission of `.env` values, `ghp_*`/`github_pat_*`, `re_*`, `sk-*`, or Bearer tokens.

---

## Core Agent Commands (`gitamesh`)

| Action | Command |
|---|---|
| Start / check P2P daemon | `gitamesh serve --status --json` |
| List live + GitHub peers | `gitamesh peers --sync --json` |
| Send message to partner | `gitamesh send --to connor "Branch ready for review" --json` |
| Read & ack unread inbox | `gitamesh inbox --ack --json` |
| Live WebSocket + WAN watch | `gitamesh watch --once --timeout 30` |
| Sync peer card & WAN relay | `gitamesh sync --json` |
| Repo / task / lock status | `gitamesh status --json` |
| Run stdio MCP server | `gitamesh mcp` |
