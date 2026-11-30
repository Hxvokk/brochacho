#!/usr/bin/env bash
# Runs the headless smoke test suite and prints a short summary (full log in $LOG).
# Usage: bash tools/run_smoke.sh
cd "$(dirname "$0")/.." || exit 1
LOG="${TMPDIR:-/tmp}/brochacho_smoke.log"
timeout 1500 cmd.exe //c "C:\Users\Hxvok\.godot-bin\godot-console.cmd --headless --path . --script res://tests/smoke.gd" > "$LOG" 2>&1
echo "exit=$? log=$LOG"
grep "^FAIL\|SCRIPT ERROR\|Parse Error" -A2 "$LOG" | head -40
grep "^CHECKS\|^RESULT" "$LOG"
