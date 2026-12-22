# Package management

How `packages.yaml`, `scripts/packages`, `scripts/profile` and `scripts/installers/` work.

`packages.yaml` is the single list of what gets installed. One entry per app, keyed by name:

```yaml
bat:                        # defaults: method brew, target all
ghostty:
  method: [cask, system]    # every method that applies to the OS runs
mangohud:
  method: system
  target: personal
inetutils:
  os: mac
```

- `method` (default `brew`), one value or a list:
  - `brew` - Homebrew formula, macOS and Linux
  - `cask` - Homebrew cask, macOS only
  - `system` - distro package via pacman, dnf or rpm-ostree, Linux only. Only missing packages are installed. apt is not covered, so nothing is installed this way on Debian/Ubuntu, WSL included. A name must exist in every one of those managers; a package that needs an extra repo gets it added in `scripts/packages` (the `scottames/ghostty` COPR on Fedora)
  - `aur` - AUR package via paru or yay, Linux only; skipped (with a message) on WSL and where there's no pacman. Only missing packages are installed
  - `flatpak` - Flathub app, installed per user (`--user`, no root), Linux only; skipped on WSL and where flatpak isn't installed (`flatpak` is itself a `system` entry). Adds the Flathub remote if missing
  - `script` - runs `scripts/installers/<name>`, after the installers it lists under `depends_on`
- `<method>: <package>` gives the package name for that method when it isn't the entry name (`flatpak: com.bambulab.BambuStudio`, `aur: solidcraft-bin`)
- `target` (default `all`): `personal` or `work` restricts the entry to machines with that profile
- `os`: `mac` or `linux`, only for the few entries where the method doesn't already imply it
- `depends_on`: one name or a list of entries that must be installed first (`bws` depends on `rust`). Script installers run after the scripts they depend on, each once, and are skipped when a dependency fails; order in the file doesn't matter. Dependencies on brew, cask, system, aur or flatpak entries need no ordering, since those methods always run before scripts. `packages list` rejects a dependency that isn't in the manifest, a cycle, and a dependency that some machine wouldn't get while still getting the dependent

`scripts/profile` decides the machine's profile: `$DOTFILES_PROFILE`, else an `export DOTFILES_PROFILE=work|personal` line in `~/.localrc`, else `work` for the usernames listed in the script (`tkye`, `tim.kye`), else `personal`. A Linux work machine needs the `~/.localrc` line.

`scripts/packages` (aliased as `packages`):
- `packages list` - what this machine gets; `--profile work|personal` and `--os mac|linux` show another machine's set, `--all` shows everything. Also validates the manifest (unknown values, duplicate names, missing installer scripts, bad `depends_on`)
- `packages install [brew] [cask] [system] [aur] [flatpak] [script]` - installs what's missing for those methods (default all, in that order). Installs Homebrew and `yq` (used to read the manifest) when absent. `brew-up` is an alias for `packages install brew cask`

The file has three sections, each in alphabetical order: Apps, CLI tools, then Fonts last. An entry goes in the section for what it is, not how it is installed (`kitty` is a script install but sits under Apps).

To add or remove something, edit `packages.yaml` and run `packages install`. Nothing is uninstalled when an entry is removed or a machine's profile excludes it.
