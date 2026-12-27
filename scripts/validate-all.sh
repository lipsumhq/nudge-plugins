#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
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
openai = load_json("openai/nudge-plans/plugin.json")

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

sv = server.get("version")
cv = claude.get("version")
ov = openai.get("version")
if not isinstance(sv, str) or not sv:
    raise SystemExit("error: server.json version must be a non-empty string")
if not (sv == cv == ov):
    raise SystemExit(
        f"error: version mismatch (server.json={sv!r}, claude={cv!r}, openai={ov!r})"
    )

if tag:
    if not tag.startswith("v") or tag[1:] != sv:
        raise SystemExit(f"error: tag {tag} does not match version {sv}")
PY

"$ROOT/scripts/build-openai-zip.sh"

if command -v claude >/dev/null 2>&1; then
  (cd "$ROOT" && claude plugin validate ./plugins/nudge && claude plugin validate .)
fi

echo "OK: all plugin and registry manifests valid"
