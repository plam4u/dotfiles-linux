# Super Productivity

[Super Productivity](https://super-productivity.com/) is a desktop task planner
and time tracker. Run from the repository root:

```sh
./bin/pm install --dry-run super-productivity
./bin/pm install super-productivity
```

On x86-64, Debian installs the app from [Flathub](https://flathub.org/apps/com.super_productivity.SuperProductivity)
for the current user. Run `flatpak update --user com.super_productivity.SuperProductivity`
to update it. Arch uses the [official Arch package](https://archlinux.org/packages/extra/x86_64/super-productivity/).

Open Super Productivity from the desktop application menu. To remove the app
while keeping your tasks and settings, run `./bin/pm uninstall super-productivity`.
