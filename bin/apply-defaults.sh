#!/usr/bin/env bash
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "${script_dir}/.." && pwd)
policy_file="${repo_root}/editor-defaults.toml"
template_file="${repo_root}/.editorconfig"
target_dir="${PWD}"
dry_run=0

usage() {
  cat <<'USAGE'
Usage: apply-defaults.sh [options]

Options:
  --target DIR   Directory that receives .editorconfig
  --policy FILE  Policy file to validate
  --dry-run      Print the destination without writing
  -h, --help     Show this text
USAGE
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      if [ "$#" -lt 2 ]; then
        printf '%s\n' 'missing value for --target' >&2
        exit 2
      fi
      target_dir="$2"
      shift 2
      ;;
    --policy)
      if [ "$#" -lt 2 ]; then
        printf '%s\n' 'missing value for --policy' >&2
        exit 2
      fi
      policy_file="$2"
      shift 2
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ ! -f "$template_file" ]; then
  printf 'missing template: %s\n' "$template_file" >&2
  exit 1
fi

if [ ! -f "$policy_file" ]; then
  printf 'missing policy: %s\n' "$policy_file" >&2
  exit 1
fi

if [ ! -d "$target_dir" ]; then
  printf 'missing target directory: %s\n' "$target_dir" >&2
  exit 1
fi

destination="${target_dir}/.editorconfig"

if [ -f "$destination" ] && cmp -s "$template_file" "$destination"; then
  printf 'unchanged: %s\n' "$destination"
  exit 0
fi

if [ "$dry_run" -eq 1 ]; then
  printf 'would write: %s\n' "$destination"
  exit 0
fi

if [ -f "$destination" ]; then
  cp "$destination" "${destination}.bak"
  printf 'backup: %s\n' "${destination}.bak"
fi

cp "$template_file" "$destination"
printf 'wrote: %s\n' "$destination"
