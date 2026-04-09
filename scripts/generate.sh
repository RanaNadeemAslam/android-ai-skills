#!/bin/bash
# generate.sh — Compiles canonical rules into tool-specific formats
#
# Usage: ./scripts/generate.sh
#
# This script reads all files from rules/ and generates:
# - claude/CLAUDE.md
# - codex/AGENTS.md
# - copilot/.github/copilot-instructions.md
# - windsurf/.windsurfrules
# - cursor/.cursorrules (legacy single-file)
#
# Cursor .mdc files (modern format) should be maintained manually
# since they require per-file YAML frontmatter with specific globs.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
RULES_DIR="$ROOT_DIR/rules"

REPO_URL="https://github.com/RanaNadeemAslam/android-ai-skills"

# Rule files in preferred order
RULE_FILES=(
    "architecture.md"
    "compose-ui.md"
    "data-layer.md"
    "dependency-injection.md"
    "navigation.md"
    "testing.md"
    "build-tooling.md"
    "performance.md"
    "security.md"
    "modern-android.md"
)

generate_tool_file() {
    local tool_name="$1"
    local output_file="$2"
    local drop_instruction="$3"

    echo "Generating $output_file..."

    mkdir -p "$(dirname "$output_file")"

    cat > "$output_file" << HEADER
# Android AI Skills — $tool_name

> $drop_instruction
> Source: $REPO_URL

You are a senior Android developer. Follow these rules strictly when writing or modifying Android/Kotlin code.

HEADER

    for rule_file in "${RULE_FILES[@]}"; do
        if [[ -f "$RULES_DIR/$rule_file" ]]; then
            echo "" >> "$output_file"
            echo "---" >> "$output_file"
            echo "" >> "$output_file"
            cat "$RULES_DIR/$rule_file" >> "$output_file"
        else
            echo "WARNING: $RULES_DIR/$rule_file not found, skipping."
        fi
    done

    echo "  -> $(wc -l < "$output_file") lines"
}

# Generate all tool-specific files
generate_tool_file "Claude Code" \
    "$ROOT_DIR/claude/CLAUDE.md" \
    "Drop this file as \`CLAUDE.md\` in your Android project root to enforce best practices in Claude Code."

generate_tool_file "OpenAI Codex" \
    "$ROOT_DIR/codex/AGENTS.md" \
    "Drop this file as \`AGENTS.md\` in your Android project root to enforce best practices in OpenAI Codex."

generate_tool_file "GitHub Copilot" \
    "$ROOT_DIR/copilot/.github/copilot-instructions.md" \
    "Drop this file at \`.github/copilot-instructions.md\` in your Android project to enforce best practices in GitHub Copilot."

generate_tool_file "Windsurf" \
    "$ROOT_DIR/windsurf/.windsurfrules" \
    "Drop this file as \`.windsurfrules\` in your Android project root to enforce best practices in Windsurf."

generate_tool_file "Cursor (Legacy Format)" \
    "$ROOT_DIR/cursor/.cursorrules" \
    "Drop this file as \`.cursorrules\` in your Android project root. For the modern .mdc format with per-file activation, see cursor/rules/"

echo ""
echo "Done! Generated files for: Claude Code, OpenAI Codex, GitHub Copilot, Windsurf, Cursor (legacy)"
echo "Note: Cursor .mdc files (modern format) are maintained manually in cursor/rules/"
