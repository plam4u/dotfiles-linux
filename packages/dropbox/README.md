# Dropbox

This package installs the Dropbox desktop client for the current user from
[Flathub’s community-maintained package](https://flathub.org/apps/com.dropbox.Client).
It supports Debian and Arch on x86-64.

Run from the repository root:

```sh
./bin/pm install --dry-run dropbox
./bin/pm install dropbox
```

Open Dropbox from your application menu and sign in to link this computer and
start syncing.

On Debian, the installer also installs `snixembed` to show Dropbox’s
AppIndicator icon in i3bar’s XEmbed tray. It starts the bridge in the current i3
session and sets it up to start at future i3 logins through the repository’s
XDG autostart configuration. If Dropbox is already running, quit and reopen it
so it detects the bridge.

To preview removal, run `./bin/pm uninstall --dry-run dropbox`. Run
`./bin/pm uninstall dropbox` to remove the app while keeping your local files.
