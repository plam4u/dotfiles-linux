# Taskwarrior TUI

```sh
./bin/pm install --dry-run taskwarrior-tui
./bin/pm install taskwarrior-tui
taskwarrior-tui
```

On Debian x86-64, install [Taskwarrior](../taskwarrior/README.md) first if
`task` is missing from your PATH. The installer checks for it before fetching
the [latest upstream release](https://github.com/kdheepak/taskwarrior-tui/releases/latest)
and verifying its published SHA-256 checksum. On Arch, the
[official Arch package](https://archlinux.org/packages/extra/x86_64/taskwarrior-tui/)
declares `task` as a native dependency.

Run `./bin/pm uninstall taskwarrior-tui` to remove the interface and keep
Taskwarrior and your tasks.
