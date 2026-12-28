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
  tar -C "$ROOT" --exclude='.git' --exclude='dist' -cf - . | tar -C "$dest" -xf -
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

echo "ALL TESTS PASSED"
