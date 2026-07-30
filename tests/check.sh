#!/usr/bin/env bash
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "${script_dir}/.." && pwd)
failures=0

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  failures=$((failures + 1))
}

pass() {
  printf 'ok: %s\n' "$1"
}

check_file() {
  if [ -f "$1" ]; then
    pass "file exists: $1"
  else
    fail "missing file: $1"
  fi
}

check_file "${repo_root}/.editorconfig"
check_file "${repo_root}/editor-defaults.toml"
check_file "${repo_root}/bin/apply-defaults.sh"

if grep -q '^root = true$' "${repo_root}/.editorconfig"; then
  pass 'editorconfig root set'
else
  fail 'editorconfig root missing'
fi

if grep -q '^indent_size = 4$' "${repo_root}/.editorconfig"; then
  pass 'python indent override present'
else
  fail 'python indent override missing'
fi

if python3 - "${repo_root}/editor-defaults.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], 'rb') as handle:
    policy = tomllib.load(handle)

assert policy['version'] == 1
assert policy['defaults']['line_endings'] == 'lf'
assert policy['languages']['python']['indent_size'] == 4
assert policy['languages']['go']['indent_style'] == 'tab'
assert policy['languages']['sshconfig']['max_line_length'] == 80
PY
then
  pass 'toml policy parses'
else
  fail 'toml policy invalid'
fi

for script in "${repo_root}/bin/apply-defaults.sh" "${repo_root}/tests/check.sh"; do
  if bash -n "$script"; then
    pass "syntax: $script"
  else
    fail "syntax: $script"
  fi
done

if [ "$failures" -ne 0 ]; then
  printf '%s checks failed\n' "$failures" >&2
  exit 1
fi

printf '%s\n' 'all checks passed'
