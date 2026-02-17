#!/usr/bin/env bash

MAX_ITERS=30
ITER=0

BOOTSTRAP="bootstrap.md"
DONE_FILE="DONE.flag"

mkdir -p reports
touch progress.md plan.md memory.md

while true; do
    ITER=$((ITER+1))
    echo "===== ITERATION $ITER ====="

    if [ "$ITER" -gt "$MAX_ITERS" ]; then
        echo "Max iterations reached."
        break
    fi

    if [ -f "$DONE_FILE" ]; then
        echo "Task completed."
        break
    fi

    # Build dynamic context
    CONTEXT_FILE=$(mktemp)

    {
        echo "----- task.md -----"
        cat task.md 2>/dev/null
        echo
        echo "----- plan.md -----"
        cat plan.md 2>/dev/null
        echo
        echo "----- progress.md -----"
        cat progress.md 2>/dev/null
        echo
        echo "----- memory.md -----"
        cat memory.md 2>/dev/null
        echo
        echo "----- file tree -----"
        find . -maxdepth 3 -type f
        echo
        echo "----- bootstrap -----"
        cat "$BOOTSTRAP"
    } > "$CONTEXT_FILE"

    # Run codex
    cat "$CONTEXT_FILE" | codex exec > agent_output.txt

    rm "$CONTEXT_FILE"

    # Apply file writes
    awk '
    /=== WRITE FILE:/ {
        path=$0
        sub("=== WRITE FILE: ", "", path)
        sub(" ===", "", path)
        getline
        content=""
        while ($0 !~ /=== END FILE ===/) {
            content = content $0 "\n"
            getline
        }
        print content > path
    }
    ' agent_output.txt

    # Append handling
    awk '
    /=== APPEND FILE:/ {
        path=$0
        sub("=== APPEND FILE: ", "", path)
        sub(" ===", "", path)
        getline
        content=""
        while ($0 !~ /=== END FILE ===/) {
            content = content $0 "\n"
            getline
        }
        print content >> path
    }
    ' agent_output.txt

    # Run pytest automatically if tests exist
    if [ -d "tests" ]; then
        pytest > reports/test_report.txt 2>&1
    fi

    # Check done
    if [ -f "$DONE_FILE" ]; then
        echo "Agent finished successfully."
        break
    fi

done

echo "Agent loop ended."

