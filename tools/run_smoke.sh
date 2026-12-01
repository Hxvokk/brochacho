#!/usr/bin/env bash
# Runs the headless smoke test suite, prints a short summary and exits with the suite's status.
# Usage: bash tools/run_smoke.sh
# Godot executable: $GODOT_BIN, else `godot` on PATH, else the Windows launcher in %USERPROFILE%\.godot-bin.
cd "$(dirname "$0")/.." || exit 1
mkdir -p "${TMPDIR:-/tmp}" 2>/dev/null
LOG="$(mktemp "${TMPDIR:-/tmp}/brochacho_smoke.XXXXXX" 2>/dev/null || mktemp ./brochacho_smoke.XXXXXX)"
ARGS=(--headless --path . --script res://tests/smoke.gd)
if [ -n "${GODOT_BIN:-}" ]; then
	timeout 1500 "$GODOT_BIN" "${ARGS[@]}" > "$LOG" 2>&1
elif command -v godot > /dev/null 2>&1; then
	timeout 1500 godot "${ARGS[@]}" > "$LOG" 2>&1
else
	timeout 1500 cmd.exe //c "%USERPROFILE%\.godot-bin\godot-console.cmd ${ARGS[*]}" > "$LOG" 2>&1
fi
STATUS=$?
echo "exit=$STATUS log=$LOG"
grep "^FAIL\|SCRIPT ERROR\|Parse Error" -A2 "$LOG" | head -40
grep "^CHECKS\|^RESULT" "$LOG"
if [ "$STATUS" -eq 0 ] && { ! grep -q "^RESULT: 0 failures" "$LOG" || grep -q "SCRIPT ERROR\|Parse Error" "$LOG"; }; then
	STATUS=1
fi
exit "$STATUS"
