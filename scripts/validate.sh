#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required to run validation." >&2
  exit 1
fi

python3 - "$REPO_ROOT" <<'PY'
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

KEBAB_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
COMPONENT_KEYS = {"skills", "agents", "commands", "hooks", "outputStyles", "themes"}


def is_valid_kebab(value: object, max_len: int = 64) -> bool:
    return isinstance(value, str) and 1 <= len(value) <= max_len and bool(KEBAB_RE.match(value))


def strip_yaml_quotes(value: str) -> str:
    value = value.strip()
    if len(value) >= 2 and value[0] == '"' and value[-1] == '"':
        inner = value[1:-1]
        inner = inner.replace('\\"', '"').replace("\\\\", "\\")
        return inner
    if len(value) >= 2 and value[0] == "'" and value[-1] == "'":
        return value[1:-1].replace("''", "'")
    return value


def parse_frontmatter(text: str) -> Tuple[Optional[Dict[str, str]], Optional[str]]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None, "must start with YAML frontmatter '---'"

    end_idx = None
    for idx in range(1, len(lines)):
        if lines[idx].strip() == "---":
            end_idx = idx
            break

    if end_idx is None:
        return None, "missing closing YAML frontmatter '---'"

    fm_lines = lines[1:end_idx]
    data: Dict[str, str] = {}
    i = 0
    while i < len(fm_lines):
        raw_line = fm_lines[i]
        stripped = raw_line.strip()
        if not stripped or stripped.startswith("#"):
            i += 1
            continue

        if raw_line.startswith((" ", "\t")):
            i += 1
            continue

        if ":" not in raw_line:
            return None, f"invalid YAML line in frontmatter: {raw_line!r}"

        key, rest = raw_line.split(":", 1)
        key = key.strip()
        val = rest.strip()

        if val in ("|", "|-", "|+", ">", ">-", ">+"):
            style = val[0]
            block_lines: List[str] = []
            i += 1
            base_indent: Optional[int] = None
            while i < len(fm_lines):
                nxt = fm_lines[i]
                if not nxt.strip():
                    block_lines.append("")
                    i += 1
                    continue
                indent = len(nxt) - len(nxt.lstrip(" "))
                if indent == 0:
                    break
                if base_indent is None:
                    base_indent = indent
                block_lines.append(nxt[base_indent:] if len(nxt) >= base_indent else nxt.lstrip(" "))
                i += 1
            while block_lines and block_lines[-1] == "":
                block_lines.pop()
            if style == ">":
                joined = " ".join(line.strip() for line in block_lines if line.strip())
            else:
                joined = "\n".join(block_lines)
            data[key] = joined
            continue

        data[key] = strip_yaml_quotes(val)
        i += 1

    return data, None


def main() -> int:
    repo_root = Path(sys.argv[1]).resolve()
    errors: list[str] = []
    warnings: list[str] = []

    print(f"Validating repository: {repo_root}")

    # 1. Validate .claude-plugin/plugin.json
    plugin_json_path = repo_root / ".claude-plugin" / "plugin.json"
    plugin_data = None
    if not plugin_json_path.is_file():
        errors.append("Missing .claude-plugin/plugin.json")
    else:
        try:
            plugin_data = json.loads(plugin_json_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"Invalid JSON in .claude-plugin/plugin.json: {exc}")
        else:
            if not isinstance(plugin_data, dict):
                errors.append(".claude-plugin/plugin.json root must be a JSON object")
            else:
                if not is_valid_kebab(plugin_data.get("name")):
                    errors.append(".claude-plugin/plugin.json 'name' must be kebab-case (1-64 chars)")
                if not isinstance(plugin_data.get("version"), str) or not plugin_data["version"].strip():
                    errors.append(".claude-plugin/plugin.json 'version' must be a non-empty string")
                if not isinstance(plugin_data.get("description"), str) or not plugin_data["description"].strip():
                    errors.append(".claude-plugin/plugin.json 'description' must be a non-empty string")

    # 2. Validate .claude-plugin/marketplace.json
    marketplace_json_path = repo_root / ".claude-plugin" / "marketplace.json"
    if not marketplace_json_path.is_file():
        errors.append("Missing .claude-plugin/marketplace.json")
    else:
        try:
            mp_data = json.loads(marketplace_json_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"Invalid JSON in .claude-plugin/marketplace.json: {exc}")
        else:
            if not isinstance(mp_data, dict):
                errors.append(".claude-plugin/marketplace.json root must be a JSON object")
            else:
                if not is_valid_kebab(mp_data.get("name")):
                    errors.append(".claude-plugin/marketplace.json 'name' must be kebab-case (1-64 chars)")

                owner = mp_data.get("owner")
                if not isinstance(owner, dict) or not isinstance(owner.get("name"), str) or not owner["name"].strip():
                    errors.append(".claude-plugin/marketplace.json 'owner.name' must be a non-empty string")

                plugins = mp_data.get("plugins")
                if not isinstance(plugins, list) or len(plugins) == 0:
                    errors.append(".claude-plugin/marketplace.json 'plugins' must be a non-empty array")
                else:
                    for idx, entry in enumerate(plugins):
                        prefix = f".claude-plugin/marketplace.json plugins[{idx}]"
                        if not isinstance(entry, dict):
                            errors.append(f"{prefix} must be an object")
                            continue
                        if not is_valid_kebab(entry.get("name")):
                            errors.append(f"{prefix}.name must be kebab-case (1-64 chars)")

                        source = entry.get("source")
                        if isinstance(source, str):
                            if not source.strip():
                                errors.append(f"{prefix}.source must not be empty")
                            elif source.startswith("."):
                                target_dir = (repo_root / source).resolve()
                                if not target_dir.is_dir():
                                    errors.append(f"{prefix}.source directory does not exist: {source}")
                                else:
                                    local_plugin_json = target_dir / ".claude-plugin" / "plugin.json"
                                    has_components = any(k in entry for k in COMPONENT_KEYS)
                                    if local_plugin_json.is_file() and entry.get("strict") is False and has_components:
                                        errors.append(
                                            f"{prefix} sets strict=false with component fields while {source}/.claude-plugin/plugin.json exists (causes Claude Code manifest conflict)"
                                        )
                        elif isinstance(source, dict):
                            if not source.get("source"):
                                errors.append(f"{prefix}.source object must include 'source'")
                        else:
                            errors.append(f"{prefix}.source must be a string or object")

    # 3. Validate skills/
    skills_dir = repo_root / "skills"
    validated_skills: list[str] = []
    if not skills_dir.is_dir():
        errors.append("Missing skills/ directory")
    else:
        skill_dirs = sorted(p for p in skills_dir.iterdir() if p.is_dir())
        if not skill_dirs:
            errors.append("No skill directories found under skills/")

        for entry in sorted(skills_dir.iterdir()):
            if entry.name.startswith("."):
                errors.append(f"Hidden entry not allowed directly under skills/: {entry.name}")
            elif entry.is_file():
                warnings.append(f"Unexpected file directly under skills/: {entry.name}")

        for sdir in skill_dirs:
            dir_name = sdir.name
            if dir_name.startswith("."):
                continue

            if not is_valid_kebab(dir_name):
                errors.append(f"skills/{dir_name}: directory name must be kebab-case (1-64 chars)")

            # Check for hidden files/dirs inside skill directory
            for sub in sdir.rglob("*"):
                rel = sub.relative_to(sdir)
                if any(part.startswith(".") for part in rel.parts):
                    errors.append(f"skills/{dir_name}: hidden file/directory not allowed ({rel})")

            skill_md = sdir / "SKILL.md"
            if not skill_md.is_file():
                errors.append(f"skills/{dir_name}: missing SKILL.md")
                continue

            content = skill_md.read_text(encoding="utf-8")
            fm, fm_err = parse_frontmatter(content)
            if fm_err is not None or fm is None:
                errors.append(f"skills/{dir_name}/SKILL.md: {fm_err}")
                continue

            fm_name = fm.get("name", "")
            if fm_name != dir_name:
                errors.append(
                    f"skills/{dir_name}/SKILL.md: frontmatter 'name' ({fm_name!r}) must match directory name ({dir_name!r})"
                )

            fm_desc = fm.get("description", "").strip()
            if not fm_desc:
                errors.append(f"skills/{dir_name}/SKILL.md: frontmatter 'description' is required and non-empty")
            elif len(fm_desc) > 1024:
                errors.append(
                    f"skills/{dir_name}/SKILL.md: frontmatter 'description' exceeds 1024 chars ({len(fm_desc)})"
                )

            validated_skills.append(dir_name)

    if warnings:
        print("\nWarnings:")
        for w in warnings:
            print(f"  - {w}")

    if errors:
        print("\nValidation FAILED:")
        for e in errors:
            print(f"  - {e}")
        return 1

    print("\nValidation PASSED:")
    print(f"  - .claude-plugin/plugin.json: OK")
    print(f"  - .claude-plugin/marketplace.json: OK")
    print(f"  - Validated skills ({len(validated_skills)}): {', '.join(validated_skills)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
PY
