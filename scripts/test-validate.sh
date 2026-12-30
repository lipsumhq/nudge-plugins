#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VALIDATE="$ROOT/scripts/validate-all.sh"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

CURRENT_VERSION="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$ROOT/server.json")"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_pass() {
  local desc="$1"
  local expected="$2"
  shift 2
  local output
  if ! output="$("$@" 2>&1)"; then
    echo "$output" >&2
    fail "$desc: expected exit 0"
  fi
  if [[ "$output" != *"$expected"* ]]; then
    echo "$output" >&2
    fail "$desc: expected output containing '$expected'"
  fi
  echo "PASS: $desc"
}

assert_fail() {
  local desc="$1"
  local expected="$2"
  shift 2
  local output
  set +e
  output="$("$@" 2>&1)"
  local status=$?
  set -e
  if [[ "$status" -eq 0 ]]; then
    echo "$output" >&2
    fail "$desc: expected non-zero exit"
  fi
  if [[ "$output" != *"$expected"* ]]; then
    echo "$output" >&2
    fail "$desc: expected output containing '$expected'"
  fi
  echo "PASS: $desc"
}

copy_repo() {
  local dest="$1"
  rm -rf "$dest"
  mkdir -p "$dest"
  tar -C "$ROOT" --exclude='.git' --exclude='dist' --exclude='.Rhistory' -cf - . | tar -C "$dest" -xf -
}

# 1. Valid real repo
assert_pass "real repo validates cleanly" \
  "OK: all plugin and registry manifests valid" \
  "$VALIDATE"

# 2. Matching tag
assert_pass "matching tag v${CURRENT_VERSION} succeeds" \
  "OK: all plugin and registry manifests valid" \
  "$VALIDATE" --tag "v${CURRENT_VERSION}"

# 3. Mismatched tag
assert_fail "mismatched tag v9.9.9 fails" \
  "tag v9.9.9 does not match version ${CURRENT_VERSION}" \
  "$VALIDATE" --tag v9.9.9

# 4. Version mismatch in temp copy
COPY_VER="$TMP_DIR/ver-mismatch"
copy_repo "$COPY_VER"
python3 - "$COPY_VER/server.json" <<'PY'
import json, sys
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
data["version"] = "9.9.9"
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
assert_fail "server.json version mismatch fails" \
  "version mismatch" \
  "$VALIDATE" --root "$COPY_VER"

# 5. Description > 100 chars in temp copy
COPY_DESC="$TMP_DIR/desc-too-long"
copy_repo "$COPY_DESC"
python3 - "$COPY_DESC/server.json" <<'PY'
import json, sys
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)
data["description"] = "x" * 101
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
PY
assert_fail "server.json description over 100 chars fails" \
  "description too long" \
  "$VALIDATE" --root "$COPY_DESC"

# 6. Skill drift in temp copy
COPY_SKILL="$TMP_DIR/skill-drift"
copy_repo "$COPY_SKILL"
printf '\ndrift\n' >> "$COPY_SKILL/skills/nudge-plans/SKILL.md"
assert_fail "root SKILL.md drift fails" \
  "differs from plugins/nudge/skills/nudge-plans/SKILL.md" \
  "$VALIDATE" --root "$COPY_SKILL"

# 7. Non-Claude manifest (.cursor-plugin/plugin.json) inside plugins/nudge fails
COPY_CURSOR="$TMP_DIR/cursor-in-claude"
copy_repo "$COPY_CURSOR"
mkdir -p "$COPY_CURSOR/plugins/nudge/.cursor-plugin"
cp "$COPY_CURSOR/cursor/nudge-plans/.cursor-plugin/plugin.json" "$COPY_CURSOR/plugins/nudge/.cursor-plugin/plugin.json"
assert_fail ".cursor-plugin inside plugins/nudge fails Claude policy check" \
  "forbidden non-Claude directory" \
  "$VALIDATE" --root "$COPY_CURSOR"

# 8. Extra image inside plugins/nudge fails
COPY_IMG="$TMP_DIR/extra-image"
copy_repo "$COPY_IMG"
cp "$COPY_IMG/plugins/nudge/.claude-plugin/icon.png" "$COPY_IMG/plugins/nudge/extra.png"
assert_fail "extra image inside plugins/nudge fails Claude policy check" \
  "forbidden image/font" \
  "$VALIDATE" --root "$COPY_IMG"

# 9. Shell/install/package-manager/settings/variable/hook/option triggers in README fail
COPY_README="$TMP_DIR/bad-readme"
copy_repo "$COPY_README"
printf '\nRun npm install with --allowedTools, edit .mcp.json and CLAUDE.md with $TOKEN on SessionStart.\n' >> "$COPY_README/plugins/nudge/README.md"
set +e
README_OUT="$("$VALIDATE" --root "$COPY_README" 2>&1)"
README_STATUS=$?
set -e
if [[ "$README_STATUS" -eq 0 ]]; then
  echo "$README_OUT" >&2
  fail "bad README should fail"
fi
for expected in \
  "install or CLI command" \
  "package manager, CDN, or shell command" \
  "settings, credentials, or agent config file reference" \
  "Claude hook event name" \
  "Claude Code CLI option" \
  "shell or template variable"; do
  if [[ "$README_OUT" != *"$expected"* ]]; then
    echo "$README_OUT" >&2
    fail "bad README missing expected diagnostic: $expected"
  fi
done
echo "PASS: commands, package manager, .mcp.json, CLAUDE.md, variable, hook, and CLI flag in README fail"

# 10. window.* / IANA-TLD code address / URI / ${user_config.name} / entity / bad link in skill fail
COPY_SKILL_POLICY="$TMP_DIR/bad-skill-policy"
copy_repo "$COPY_SKILL_POLICY"
BAD_LINE=$'\nUse window.top, bar.show(), example.com/path, {last.<track>.at}, nudge://about, ${user_config.name}, &#39;, and [bad](a b).\n'
for target in \
  "plugins/nudge/skills/nudge-plans/SKILL.md" \
  "skills/nudge-plans/SKILL.md" \
  "antigravity/nudge-plans/skills/nudge-plans/SKILL.md" \
  "cursor/nudge-plans/skills/nudge-plans/SKILL.md" \
  "openai/nudge-plans/skills/nudge-plans/SKILL.md"; do
  printf '%s' "$BAD_LINE" >> "$COPY_SKILL_POLICY/$target"
done
set +e
SKILL_OUT="$("$VALIDATE" --root "$COPY_SKILL_POLICY" 2>&1)"
SKILL_STATUS=$?
set -e
if [[ "$SKILL_STATUS" -eq 0 ]]; then
  echo "$SKILL_OUT" >&2
  fail "bad skill policy should fail"
fi
for expected in \
  "window.* address-like code expression" \
  "domain-like dotted identifier ('show' is an IANA TLD)" \
  "domain-like dotted identifier ('com' is an IANA TLD)" \
  "domain-like placeholder identifier ('at' is an IANA TLD)" \
  "URI scheme or web address outside README/manifest link fields" \
  "shell or template variable" \
  "HTML character entity" \
  "non-plain markdown link target"; do
  if [[ "$SKILL_OUT" != *"$expected"* ]]; then
    echo "$SKILL_OUT" >&2
    fail "bad skill policy missing expected diagnostic: $expected"
  fi
done
echo "PASS: address-like code, domain path, URI, template option, HTML entity, and bad link in skill fail"

echo "ALL TESTS PASSED"
