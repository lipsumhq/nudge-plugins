#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG="$ROOT/openai/nudge-plans"
OUT="$ROOT/dist/nudge-chatgpt-plugin.zip"

for rel in "skills/nudge-plans/SKILL.md" "skills/nudge-plans/references/plan-guide.md"; do
  if ! cmp -s "$ROOT/plugins/nudge/$rel" "$PKG/$rel"; then
    echo "error: openai/nudge-plans/$rel differs from plugins/nudge/$rel" >&2
    exit 1
  fi
done

mkdir -p "$ROOT/dist"
rm -f "$OUT"

(
  cd "$PKG"
  COPYFILE_DISABLE=1 zip -X -r "$OUT" .codex-plugin .mcp.json skills assets -x '*.DS_Store' '__MACOSX/*'
)

python3 - "$OUT" <<'PY'
import json
import sys
import zipfile

zip_path = sys.argv[1]
with zipfile.ZipFile(zip_path) as zf:
    names = zf.namelist()
    bad = [n for n in names if ".DS_Store" in n or n.startswith("__MACOSX/")]
    if bad:
        raise SystemExit(f"error: forbidden files in ZIP: {bad}")

    name_set = set(names)
    assert ".codex-plugin/plugin.json" in name_set, "missing .codex-plugin/plugin.json in ZIP"
    assert ".mcp.json" in name_set, "missing .mcp.json in ZIP"
    assert "skills/nudge-plans/SKILL.md" in name_set, "missing skills/nudge-plans/SKILL.md in ZIP"
    assert "skills/nudge-plans/references/plan-guide.md" in name_set, "missing skills/nudge-plans/references/plan-guide.md in ZIP"

    plugin = json.loads(zf.read(".codex-plugin/plugin.json").decode("utf-8"))
    mcp = json.loads(zf.read(".mcp.json").decode("utf-8"))

    assert plugin["skills"] == "./skills/", f"unexpected skills path: {plugin.get('skills')!r}"
    assert plugin["mcpServers"] == "./.mcp.json", f"unexpected mcpServers path: {plugin.get('mcpServers')!r}"
    assert len(plugin["description"]) <= 1024, f"description too long: {len(plugin['description'])}"

    iface = plugin["interface"]
    assert len(iface["displayName"]) <= 30, f"displayName too long: {len(iface['displayName'])}"
    assert len(iface["shortDescription"]) <= 30, f"shortDescription too long: {len(iface['shortDescription'])}"
    assert "\n" not in iface["shortDescription"], "shortDescription must be single line"
    assert len(iface["longDescription"]) <= 4000, f"longDescription too long: {len(iface['longDescription'])}"
    assert len(iface["defaultPrompt"]) == 3, f"expected 3 defaultPrompts, got {len(iface['defaultPrompt'])}"

    oai = plugin["extensions"]["com.openai"]
    assert "onboardingSkill" not in oai, "onboardingSkill must be omitted"

    review = oai["review"]
    for forbidden in ("demo_recording_url", "test_credentials", "reviewer_instructions"):
        assert forbidden not in review, f"forbidden review key present: {forbidden}"

    tc = review["test_cases"]
    assert len(tc["positive"]) == 5, f"expected 5 positive test cases, got {len(tc['positive'])}"
    assert len(tc["negative"]) == 3, f"expected 3 negative test cases, got {len(tc['negative'])}"

    for key in ("composerIcon", "composerIconDark", "logo", "logoDark"):
        rel = iface[key].removeprefix("./")
        assert rel in name_set, f"missing asset in ZIP: {rel}"

    server_cfg = mcp["mcpServers"]["nudge"]
    assert server_cfg["url"] == "https://nudge.lipsum.fun/mcp"
    auth = server_cfg["extensions"]["com.openai"]["auth"]
    assert auth["type"] == "oauth"
    assert auth["client"]["mode"] == "dcr"
    for key in ("authorizationUrl", "tokenUrl", "registrationUrl"):
        assert auth[key].startswith("https://"), f"invalid {key}: {auth[key]!r}"

    print(
        f"OK: {zip_path} "
        f"(description={len(plugin['description'])}, "
        f"displayName={len(iface['displayName'])}, "
        f"shortDescription={len(iface['shortDescription'])}, "
        f"longDescription={len(iface['longDescription'])}, "
        f"positive={len(tc['positive'])}, negative={len(tc['negative'])}, "
        f"files={len(names)})"
    )
PY
