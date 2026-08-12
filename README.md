# editor-defaults

Editor defaults for indentation, whitespace, and line endings. The repository keeps one shared EditorConfig template, a TOML policy file for per-language overrides, and a small installer for existing projects.

## Quick start

```sh
./bin/apply-defaults.sh --dry-run --target ../my-project
./bin/apply-defaults.sh --target ../my-project
```

The first run prints the destination and changes nothing. The second writes `.editorconfig` and saves an existing file as `.editorconfig.bak`.

## Options

| Flag | Default | Purpose |
| --- | --- | --- |
| `--target DIR` | current directory | Directory that receives `.editorconfig` |
| `--policy FILE` | `editor-defaults.toml` | Policy file to validate and report |
| `--dry-run` | off | Print the planned destination without writing |
| `--help` | off | Show usage text |
| `-h` | off | Alias for `--help` |

| Exit code | Meaning |
| --- | --- |
| `0` | File written, unchanged, or dry run completed |
| `1` | Missing template, policy, or target directory |
| `2` | Invalid command line option |

## Policy layout

`editor-defaults.toml` carries language groups for Python, Go, shell, Markdown, TOML, and SSH config files. `.editorconfig` is the portable output consumed by editors.

```toml
[languages.python]
extensions = ['py', 'pyi']
indent_size = 4
max_line_length = 100
```

## Sample output

```text
$ ./bin/apply-defaults.sh --target ../site
backup: ../site/.editorconfig.bak
wrote: ../site/.editorconfig

$ ./bin/apply-defaults.sh --target ../site
unchanged: ../site/.editorconfig
```

## SSH config files

Files named `config` or `ssh_config` use two-space indentation and an 80-column soft limit. See `docs/ssh-config-notes.md` for a short editing checklist.

## Tests

```sh
./tests/check.sh
```

The check script parses the TOML policy with Python's standard library, checks required EditorConfig keys, and runs `bash -n` over the shell entry points.
