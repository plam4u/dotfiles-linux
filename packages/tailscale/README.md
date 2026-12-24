# Tailscale and Taildrop

```sh
./bin/pm install --dry-run tailscale
./bin/pm install tailscale
```

Debian uses the [official installer](https://tailscale.com/install.sh) when
Tailscale is missing. If its checksum changes, review the new script before
updating the digest. Arch uses the distribution package.

Run from your own systemd login session. The installer enables tailscaled
at boot and taildrop.service at login. Reading the inbox requires local
Tailscale operator access, which also allows changing network settings.
The installer assigns your account if the operator is unset and stops if
another account holds that role.

Follow the sign-in prompt if needed. [Taildrop](https://tailscale.com/docs/features/taildrop)
must be allowed in your tailnet. While your user manager is running, the
receiver moves incoming files to the directory printed by `xdg-user-dir DOWNLOAD`
and numbers duplicates. Restart the service after changing that directory.

```sh
systemctl --user status taildrop.service
journalctl --user -u taildrop.service
```

Preview removal with `./bin/pm uninstall --dry-run tailscale`. As with other
packages, pm removes shared manifest dependencies too, including Debian's
CA certificates and user D-Bus package. Review the plan before proceeding.
To stop only automatic downloads, use `systemctl --user disable --now taildrop.service`.
