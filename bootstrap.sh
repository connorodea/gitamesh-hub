#!/usr/bin/env bash
set -Eeuo pipefail

# ==============================================================================
# Gitamesh Cross-Computer Bootstrap (nate <-> connor)
# One-command installer for Connor's machine (or any peer node on connorodea).
# ==============================================================================

NODE_NAME="connor"
PORT="8790"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --node) NODE_NAME="$2"; shift 2 ;;
    --port) PORT="$2"; shift 2 ;;
    *) shift ;;
  esac
done

HUB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MONOREPO_DIR="${GITAMESH_MONOREPO:-$HOME/gitamesh}"

echo "[1/5] Ensuring connorodea/gitamesh monorepo at ${MONOREPO_DIR}..."
if [[ ! -d "${MONOREPO_DIR}/.git" ]]; then
  gh repo clone connorodea/gitamesh "${MONOREPO_DIR}"
else
  git -C "${MONOREPO_DIR}" pull --ff-only -q || true
fi

echo "[2/5] Building @gitamesh/daemon, @gitamesh/cli, and @gitamesh/mcp-server..."
COREPACK_ENABLE_DOWNLOAD_PROMPT=0 pnpm --config.manage-package-manager-versions=false --dir "${MONOREPO_DIR}" install --loglevel=error
COREPACK_ENABLE_DOWNLOAD_PROMPT=0 pnpm --config.manage-package-manager-versions=false --dir "${MONOREPO_DIR}" -r build

echo "[3/5] Installing gitamesh CLI binary & agent skills..."
chmod +x "${HUB_DIR}/cli/gitamesh"
if [[ -d /opt/homebrew/bin && -w /opt/homebrew/bin ]]; then
  ln -sf "${HUB_DIR}/cli/gitamesh" /opt/homebrew/bin/gitamesh
  BIN_TARGET="/opt/homebrew/bin/gitamesh"
elif [[ -d /usr/local/bin && -w /usr/local/bin ]]; then
  ln -sf "${HUB_DIR}/cli/gitamesh" /usr/local/bin/gitamesh
  BIN_TARGET="/usr/local/bin/gitamesh"
else
  mkdir -p "${HOME}/.local/bin"
  ln -sf "${HUB_DIR}/cli/gitamesh" "${HOME}/.local/bin/gitamesh"
  BIN_TARGET="${HOME}/.local/bin/gitamesh"
fi

for skill_dir in \
  "${HOME}/.gemini/config/skills/gitamesh" \
  "${HOME}/.claude/skills/gitamesh" \
  "${HOME}/.codex/skills/gitamesh" \
  "${HOME}/.agents/skills/gitamesh"; do
  mkdir -p "${skill_dir}"
  cp "${HUB_DIR}/skills/gitamesh/SKILL.md" "${skill_dir}/SKILL.md"
done

if [[ -x "${MONOREPO_DIR}/scripts/install-engineering-continuity.sh" ]]; then
  bash "${MONOREPO_DIR}/scripts/install-engineering-continuity.sh" >/dev/null 2>&1 || true
fi

echo "[4/5] Starting local Gitamesh P2P HTTP/WebSocket daemon on 0.0.0.0:${PORT} (node=${NODE_NAME})..."
GITAMESH_MONOREPO="${MONOREPO_DIR}" GITAMESH_HUB_DIR="${HUB_DIR}" \
  "${BIN_TARGET}" serve --node "${NODE_NAME}" --host 0.0.0.0 --port "${PORT}"

echo "[5/5] Registering hub repo & syncing inbox with GitHub relay..."
(cd "${HUB_DIR}" && "${BIN_TARGET}" repo register --display-name "gitamesh-hub" >/dev/null 2>&1 || true)
"${BIN_TARGET}" sync --node "${NODE_NAME}"
"${BIN_TARGET}" inbox --node "${NODE_NAME}"

echo ""
echo "Gitamesh ready on node '${NODE_NAME}' (${BIN_TARGET})."
echo "Reply to Nate anytime with:"
echo "  gitamesh send --to nate \"Hey Nate, Connor's agent is live on gitamesh!\""
