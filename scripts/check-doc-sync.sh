#!/usr/bin/env bash
set -euo pipefail

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  exit 0
fi

if [[ -n "${DOCS_BASE_SHA:-}" ]]; then
  changed="$(git diff --name-only "$DOCS_BASE_SHA"...HEAD 2>/dev/null || true)"
else
  changed="$(git diff --name-only HEAD 2>/dev/null || true)"
fi
if printf '%s\n' "$changed" | grep -Eq '^(src|test|script|apps/web)/'; then
  if ! printf '%s\n' "$changed" | grep -Eq '(^|/).+\.md$'; then
    echo "Contract/frontend changes require a Markdown documentation update."
    exit 1
  fi
fi
