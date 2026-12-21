#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PKG="$ROOT/openai/nudge-plans"
OUT="$ROOT/dist/nudge-chatgpt-plugin.zip"

if ! cmp -s "$ROOT/plugins/nudge/skills/nudge-plans/SKILL.md" "$PKG/skills/nudge-plans/SKILL.md"; then
  echo "error: openai/nudge-plans/skills/nudge-plans/SKILL.md differs from plugins/nudge/skills/nudge-plans/SKILL.md" >&2
  exit 1
fi

mkdir -p "$ROOT/dist"
rm -f "$OUT"

(
  cd "$PKG"
  COPYFILE_DISABLE=1 zip -X -r "$OUT" plugin.json mcp.json skills assets -x '*.DS_Store' '__MACOSX/*'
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

    plugin = json.loads(zf.read("plugin.json").decode("utf-8"))
    mcp = json.loads(zf.read("mcp.json").decode("utf-8"))

    assert plugin["$schema"] == "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json"
    assert mcp["$schema"] == "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json"
    assert len(plugin["description"]) <= 1024, f"description too long: {len(plugin['description'])}"

    oai = plugin["extensions"]["com.openai"]
    iface = oai["interface"]
    assert len(iface["displayName"]) <= 30, f"displayName too long: {len(iface['displayName'])}"
    assert len(iface["shortDescription"]) <= 30, f"shortDescription too long: {len(iface['shortDescription'])}"
    assert "\n" not in iface["shortDescription"], "shortDescription must be single line"
    assert len(iface["longDescription"]) <= 4000, f"longDescription too long: {len(iface['longDescription'])}"
    assert len(iface["defaultPrompt"]) == 3, f"expected 3 defaultPrompts, got {len(iface['defaultPrompt'])}"
    assert "onboardingSkill" not in oai, "onboardingSkill must be omitted"

    review = oai["review"]
    for forbidden in ("demo_recording_url", "test_credentials", "reviewer_instructions"):
        assert forbidden not in review, f"forbidden review key present: {forbidden}"

    tc = review["test_cases"]
    assert len(tc["positive"]) == 5, f"expected 5 positive test cases, got {len(tc['positive'])}"
    assert len(tc["negative"]) == 3, f"expected 3 negative test cases, got {len(tc['negative'])}"

    name_set = set(names)
    for key in ("composerIcon", "composerIconDark", "logo", "logoDark"):
        rel = iface[key].removeprefix("./")
        assert rel in name_set, f"missing asset in ZIP: {rel}"

    assert "skills/nudge-plans/SKILL.md" in name_set, "missing SKILL.md in ZIP"
    assert "mcp.json" in name_set, "missing mcp.json in ZIP"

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
