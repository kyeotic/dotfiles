# Shortcuts for the scripts in scripts/. `just` is installed by the package
# system, so a fresh machine starts with the curl bootstrap in README.md
# (or scripts/install), not with this file.

root := justfile_directory()

# List the recipes
default:
    @just --justfile "{{ justfile() }}" --list

# Run the full bootstrap again (idempotent): OS prerequisites, then init
install:
    "{{ root }}/scripts/install"

# Shell, packages, stow, secrets, then the optional setup prompts
init:
    "{{ root }}/scripts/init"

# List what this machine gets; `packages install [brew cask system aur flatpak script]` installs it
packages *args='list':
    "{{ root }}/scripts/packages" {{ args }}

# Install missing Homebrew formulae and casks
brew-up:
    "{{ root }}/scripts/packages" install brew cask

# Re-link home/ and .config/ into ~
stow:
    "{{ root }}/scripts/stow"

# Mount the ark partition (Steam library) at /ark; Linux only
[linux]
ark:
    "{{ root }}/linux/base/setup-ark"

# Apply the system config (/etc files, firewall) and enable desktop services; Linux only
[linux]
linux:
    "{{ root }}/linux/setup"

# Install or update the desktop tools from Omarchy's repo (Omasnap screenshots); Linux only
[linux]
desktop:
    "{{ root }}/linux/arch/setup-desktop"

# Install or update Superwhisper dictation (F9 hold, Super+Ctrl+X); Linux only
[linux]
dictation:
    "{{ root }}/linux/arch/setup-dictation"

# Switch the mouse cursor theme/size: no args lists, `pick` is a live picker; Linux only
[linux]
cursor *args:
    "{{ root }}/linux/arch/cursor-theme" {{ args }}

# Install the boot splash theme with linux/arch/plymouth/background.png (disk-unlock screen); Linux only
[linux]
plymouth:
    "{{ root }}/linux/arch/setup-plymouth"

# Recover stowed files that were replaced by real copies (--list only prints them)
drift *args:
    "{{ root }}/scripts/stow-drift" {{ args }}

# Write shared secrets from the vault (~/.vault-env and friends)
secrets:
    cd "{{ root }}" && vault-sync sync

# Print this machine's profile: work or personal
profile:
    @"{{ root }}/scripts/profile"

# Apply the nix-darwin system defaults
[macos]
nix-switch:
    "{{ root }}/nix/switch"
