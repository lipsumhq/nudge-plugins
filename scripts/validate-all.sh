#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TAG=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --tag)
      if [[ $# -lt 2 ]]; then
        echo "error: --tag requires a value" >&2
        exit 1
      fi
      TAG="$2"
      shift 2
      ;;
    --root)
      if [[ $# -lt 2 ]]; then
        echo "error: --root requires a value" >&2
        exit 1
      fi
      ROOT="$(cd "$2" && pwd)"
      shift 2
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

python3 - "$ROOT" "$TAG" <<'PY'
import filecmp
import json
import os
import sys

root, tag = sys.argv[1], sys.argv[2]

def load_json(rel_path: str) -> dict:
    full_path = os.path.join(root, rel_path)
    with open(full_path, "r", encoding="utf-8") as f:
        return json.load(f)

server = load_json("server.json")
claude = load_json("plugins/nudge/.claude-plugin/plugin.json")
agy = load_json("antigravity/nudge-plans/.antigravity-plugin/plugin.json")
cursor = load_json("cursor/nudge-plans/.cursor-plugin/plugin.json")
codex = load_json("openai/nudge-plans/.codex-plugin/plugin.json")
gemini = load_json("gemini-extension.json")

expected_schema = "https://static.modelcontextprotocol.io/schemas/2025-12-11/server.schema.json"
if server.get("$schema") != expected_schema:
    raise SystemExit(f"error: unexpected server.json $schema: {server.get('$schema')!r}")

if server.get("name") != "io.github.lipsumhq/nudge":
    raise SystemExit(f"error: unexpected server.json name: {server.get('name')!r}")

if server.get("title") != "Nudge":
    raise SystemExit(f"error: unexpected server.json title: {server.get('title')!r}")

icons = server.get("icons")
if not isinstance(icons, list) or not icons:
    raise SystemExit("error: server.json icons must be a non-empty array")
for icon in icons:
    src = icon.get("src") if isinstance(icon, dict) else None
    if not isinstance(src, str) or not src.startswith("https://nudge.lipsum.fun/"):
        raise SystemExit(f"error: unexpected server.json icon src: {src!r}")

desc = server.get("description")
if not isinstance(desc, str) or not desc.strip():
    raise SystemExit("error: server.json description must be a non-empty string")
if len(desc) > 100:
    raise SystemExit(f"error: server.json description too long ({len(desc)} > 100)")

expected_remotes = [{"type": "streamable-http", "url": "https://nudge.lipsum.fun/mcp"}]
if server.get("remotes") != expected_remotes:
    raise SystemExit(f"error: unexpected server.json remotes: {server.get('remotes')!r}")

versions = {
    "server.json": server.get("version"),
    "claude": claude.get("version"),
    "antigravity": agy.get("version"),
    "cursor": cursor.get("version"),
    "codex": codex.get("version"),
    "gemini": gemini.get("version"),
}
sv = versions["server.json"]
if not isinstance(sv, str) or not sv:
    raise SystemExit("error: server.json version must be a non-empty string")
if len(set(versions.values())) != 1:
    details = ", ".join(f"{k}={v!r}" for k, v in versions.items())
    raise SystemExit(f"error: version mismatch ({details})")

if tag:
    if not tag.startswith("v") or tag[1:] != sv:
        raise SystemExit(f"error: tag {tag} does not match version {sv}")

# Verify MCP URL consistency across all agent configs
claude_mcp = load_json("plugins/nudge/.mcp.json")
agy_mcp = load_json("antigravity/nudge-plans/mcp_config.json")
cursor_mcp = load_json("cursor/nudge-plans/.mcp.json")
codex_mcp = load_json("openai/nudge-plans/.mcp.json")
expected_url = "https://nudge.lipsum.fun/mcp"
assert claude_mcp["mcpServers"]["nudge"]["url"] == expected_url
assert agy_mcp["mcpServers"]["nudge"]["url"] == expected_url
assert cursor_mcp["mcpServers"]["nudge"]["url"] == expected_url
assert codex_mcp["mcpServers"]["nudge"]["url"] == expected_url
assert gemini["mcpServers"]["nudge"]["httpUrl"] == expected_url

# Verify marketplaces point to existing plugin directories
claude_mkt = load_json(".claude-plugin/marketplace.json")
cursor_mkt = load_json(".cursor-plugin/marketplace.json")
codex_mkt = load_json(".agents/plugins/marketplace.json")
for label, mkt, key in (
    ("claude marketplace", claude_mkt, lambda p: p["source"]),
    ("cursor marketplace", cursor_mkt, lambda p: p["source"]),
    ("codex marketplace", codex_mkt, lambda p: p["source"]["path"]),
):
    plugins = mkt.get("plugins") or []
    assert plugins, f"error: {label} has no plugins"
    for entry in plugins:
        rel = key(entry).removeprefix("./")
        full = os.path.join(root, rel)
        if not os.path.isdir(full):
            raise SystemExit(f"error: {label} path does not exist: {rel}")

# Verify skill files byte-for-byte parity across root, Claude, Antigravity, Cursor, and OpenAI/Codex
for skill_rel in ("skills/nudge-plans/SKILL.md", "skills/nudge-plans/references/plan-guide.md"):
    canonical = os.path.join(root, "plugins/nudge", skill_rel)
    for prefix in ("", "antigravity/nudge-plans", "cursor/nudge-plans", "openai/nudge-plans"):
        rel = os.path.join(prefix, skill_rel) if prefix else skill_rel
        target = os.path.join(root, rel)
        if not os.path.isfile(target) or not filecmp.cmp(canonical, target, shallow=False):
            raise SystemExit(f"error: {rel} differs from plugins/nudge/{skill_rel}")
PY

python3 "$SCRIPT_DIR/check-claude-policy.py" "$ROOT"

"$ROOT/scripts/build-openai-zip.sh"

if command -v claude >/dev/null 2>&1; then
  if claude plugin validate --help 2>&1 | grep -q -- '--profile'; then
    (cd "$ROOT" && claude plugin validate --profile directory --strict ./plugins/nudge && claude plugin validate --strict .)
  else
    (cd "$ROOT" && claude plugin validate ./plugins/nudge && claude plugin validate .)
  fi
fi

if command -v agy >/dev/null 2>&1; then
  (cd "$ROOT" && agy plugin validate --strict ./antigravity/nudge-plans)
fi

echo "OK: all plugin and registry manifests valid"
