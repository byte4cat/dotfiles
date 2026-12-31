# byte4cat's Dotfiles

![https://img.shields.io/static/v1?label=made%20with&message=love&color=red](https://img.shields.io/static/v1?label=made%20with&message=love&color=red)
![https://img.shields.io/static/v1?label=license&message=MIT&color=blue](https://img.shields.io/static/v1?label=license&message=MIT&color=blue)

This repository contains my personal configuration files (dotfiles) and a powerful, modular set of installation and synchronization scripts to automate the setup of a new development machine from scratch. The primary script is designed to be idempotent, meaning it can be run multiple times without causing issues.

---

## Features

- **Modular Automation**: Tasks are separated into specialized scripts (`install_arch_default_pkgs`, `sync_dotfiles`, `post_sync_setup`, `sync_pkgs`) and orchestrated by a single master script (`install`).
- **Clean Symlinking**: Uses `stow` to manage symbolic links cleanly from the `modules/` directory, keeping the home directory tidy.
- **Declarative Package Management**: Package lists are managed externally in the `requirements/` directory.
- **Package Syncing**: A dedicated script (`sync_pkgs`) compares the lists with the installed system and prints what is missing on either side.
- **Arch Linux Focus**: Optimized for Arch Linux and the `yay` AUR helper.
- **Self-Contained**: The repository structure follows a standard `bin/`, `lib/`, `requirements/` layout for high maintainability.

---

## Installation

The complete environment setup is handled by the master script, `path_to_repo/install`.

### Step 1: Clone the Repository

```bash
git clone https://github.com/byte4cat/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

The scripts and shell config expect the repository at `~/dotfiles`.
Wallpapers are stored with Git LFS; the installer runs `git lfs pull`.
If you have access to the private submodule (`private/`), fetch it too:

```bash
git submodule update --init
```


### Step 2: Run the Master Setup Script

The `install` script will guide you through the process, asking what this machine should install before it installs packages and deploys configurations.

```bash
# Ensure the script has execution permission (it should, but good practice)
chmod +x ./install

# Run the full setup
./install
```

---

## Post-Installation Steps

After the script finishes, a few manual steps might be required:

1.  **Restart Your Terminal**: For all changes (especially `zsh` and shell aliases) to take effect.
2.  **Re-login for Docker**: On Linux, you need to log out and log back in for the Docker group permissions to apply.
3.  **Install Tmux Plugins**: Open `tmux` and press `prefix` + `I` (capital I) to fetch the plugins defined in `tmux.conf`.

---

## Customization

### Package Lists

The lists of packages to install are managed in separate files for simplicity:

- `requirements/base.txt`, `dev.txt`, `desktop.txt`: required packages installed via `pacman`.
- `requirements/aur.txt`: required AUR packages installed via `yay`.
- `requirements/go.txt`: Go tools installed via `go install`.
- `requirements/cargo.txt`: Rust tools Arch does not package, installed via `cargo install --locked`.

The machine's install choices (see below) select the rest, all installed via `yay`, so a list may mix repo and AUR packages:

- `requirements/desktops/`: one list per desktop (`hyprland.txt`, `sway.txt`, `i3.txt`) plus `wayland.txt`, shared by Hyprland and Sway.
- `requirements/login/`: one list per login screen (`sddm.txt`, `ly.txt`).
- `requirements/features/`: `network.txt`, `bluetooth.txt`, `docker.txt`, `fail2ban.txt`, `power.txt`; each also turns on its service.
- `requirements/apps.txt`, `aur-apps.txt`: optional apps for every machine.
- `requirements/devices/`: optional apps for only fixed desktops (`desktop.txt`, e.g. Sunshine) or only laptops (`laptop.txt`, e.g. Moonlight).
- `requirements/hosts/<hostname>.txt`: kernel, boot and drivers for one machine.

To add or remove packages, edit these files. Run `./bin/sync_pkgs` to compare the lists this machine selects with what is installed, and `./bin/install_missing_pkgs` to pick from what is missing and install only that, without upgrading the system.

### Install choices per machine

`requirements/hosts/<hostname>.conf` records what a machine installs: device
type, desktops, login screen, features, built-in keyboard and the optional apps
it leaves out (`exclude`). `lib/host_config` describes the keys.

- The first `./install` on a machine asks with checkbox menus (Tab or `x` toggles, `a` selects all, Enter confirms) and writes the file. Commit it to keep the choices.
- With the file in place, `./install` shows the choices, asks once and runs without further questions.
- `./install --reconfigure` (or `./bin/configure_host`) opens the menus again with the saved choices.
- `DOTFILES_HOST=<host> ./install` uses another machine's file.

Turning something off never uninstalls it. An optional app that fails to
install is reported at the end instead of stopping the install.

### Firewall

`ufw` is installed on every machine. The installer turns it on with incoming
connections blocked, except LocalSend, SSH when `sshd` is enabled, and Sunshine
from private networks where it is installed. A firewall that is already on keeps
its rules.

Ports that Docker publishes bypass ufw. On laptops the installer therefore writes
`/etc/docker/daemon.json` so that they listen on 127.0.0.1 only; publish with an
address (`-p 0.0.0.0:8080:80`) to open one.

### Laptops

- The bar shows the battery; hover for the charge rate and time left, click the profile icon to switch the power profile.
- The quick menu has the charge limit, the external monitor modes and, for a Wi-Fi with both 2.4 and 5 GHz, a switch to stay on 5 GHz.
- The install menu can turn Caps Lock into Ctrl and swap Win and Alt on the built-in keyboard (Hyprland only). To change it later, run `./bin/configure_host` and `hyprctl reload`.
- Fingerprint reader: run `fprintd-enroll` once; the lock screen then accepts it next to the password.
- Firmware updates are never installed automatically: `fwupdmgr refresh && fwupdmgr get-updates`, then `fwupdmgr update`.

### Deployments

Configuration files live in `modules/` (and `private/modules/` when the
submodule is present). Each subdirectory is a `stow` package; run
`./bin/sync_dotfiles` to link them all into `~`.

### Per-host files

A file can have variants named `name##hostname.<host>`, `name##os.<OS>` or
`name##default`. `sync_dotfiles` links `name` to the first variant that
matches, in that order; the variants themselves are never stowed.

---

## Structure

- `install`: asks for the install choices if this machine has none, then runs the three steps below in order.
- `bin/configure_host`: the menus; writes `requirements/hosts/<hostname>.conf`.
- `bin/install_arch_default_pkgs`: installs the `requirements/` lists the choices select, toolchains and services.
- `bin/sync_dotfiles`: resolves `##` variants and stows `modules/` into `~`.
- `bin/post_sync_setup`: nvim plugins, `git lfs pull`, wallpaper and theme setup.
- `modules/`: one `stow` package per program.
- `modules/scripts/.local/bin`: `byte4work-*` helper scripts; libraries they source are in `modules/scripts/.local/lib/byte4work`.
- `nix/`: a NixOS configuration I am experimenting with; nothing here uses it.

