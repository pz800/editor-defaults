# SSH config editing notes

Use the shared defaults when editing `~/.ssh/config` or repository-local `ssh_config` files.

## Formatting

- Use two spaces for indentation.
- Keep lines at or below 80 columns where practical.
- Put one `Host` block per logical host or pattern.
- Keep `HostName`, `User`, and `IdentityFile` near the top of each block.
- Do not commit private keys or personal host aliases.

## Example

```sshconfig
Host build
  HostName build.internal
  User deploy
  IdentityFile ~/.ssh/id_build
  ServerAliveInterval 30
```

## Applying defaults

```sh
./bin/apply-defaults.sh --dry-run --target ~/.ssh
./bin/apply-defaults.sh --target ~/.ssh
```

The installer only writes `.editorconfig`; it does not rewrite `~/.ssh/config`. Review the backup before replacing an existing editor configuration.
