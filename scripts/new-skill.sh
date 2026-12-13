#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

usage() {
  cat <<'EOF'
Usage: ./scripts/new-skill.sh <skill-name> [description]

Arguments:
  skill-name   kebab-case identifier (^[a-z0-9]+(-[a-z0-9]+)*$, max 64 chars)
  description  Optional description for YAML frontmatter (<= 1024 chars)
EOF
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage >&2
  exit 1
fi

if [[ "$1" == "-h" || "$1" == "--help" ]]; then
  usage
  exit 0
fi

SKILL_NAME="$1"
DESCRIPTION="${2:-TODO: このスキルが何をするか、どのような依頼のときに使用すべきかを1024文字以内で記述してください。}"

if [[ ${#SKILL_NAME} -gt 64 ]]; then
  echo "Error: skill-name must be 64 characters or fewer (got ${#SKILL_NAME})." >&2
  exit 1
fi

if [[ ! "$SKILL_NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "Error: skill-name must match ^[a-z0-9]+(-[a-z0-9]+)*$ (lowercase alphanumeric with single hyphens)." >&2
  exit 1
fi

if [[ ${#DESCRIPTION} -gt 1024 ]]; then
  echo "Error: description must be 1024 characters or fewer (got ${#DESCRIPTION})." >&2
  exit 1
fi

SKILL_DIR="${REPO_ROOT}/skills/${SKILL_NAME}"
SKILL_FILE="${SKILL_DIR}/SKILL.md"

if [[ -e "$SKILL_DIR" ]]; then
  echo "Error: skill directory already exists: ${SKILL_DIR}" >&2
  exit 1
fi

# Escape backslashes and double quotes for safe YAML double-quoted scalar
ESCAPED_DESCRIPTION="${DESCRIPTION//\\/\\\\}"
ESCAPED_DESCRIPTION="${ESCAPED_DESCRIPTION//\"/\\\"}"

mkdir -p "$SKILL_DIR"

cat > "$SKILL_FILE" <<EOF
---
name: ${SKILL_NAME}
description: "${ESCAPED_DESCRIPTION}"
license: MIT
---

# ${SKILL_NAME}

## 目的

このスキルで解決したい課題・提供する価値を記載してください。

## 適用条件（いつ使うか）

- 条件1
- 条件2

## 手順

1. 手順1を記載してください。
2. 手順2を記載してください。
3. 必要に応じて \`references/\` 配下に詳細ドキュメントを追加し、ここから参照してください。

## 出力フォーマット

- **要約**: 実施内容の簡潔なまとめ
- **結果**: 具体的な出力や変更点

## 制約・注意事項

- 制約事項や確認ポイントを記載してください。
EOF

echo "Created: ${SKILL_FILE}"
echo ""
echo "Next steps:"
echo "  1. Edit ${SKILL_FILE}"
echo "  2. Run ./scripts/validate.sh"
echo "  3. Optional CLI checks: gh skill publish --dry-run / claude plugin validate ."
