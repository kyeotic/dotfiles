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

# Run scripts/packages, by default listing what this machine gets
packages *args='list':
    "{{ root }}/scripts/packages" {{ args }}

# Install missing packages; methods: brew cask system script (default all)
packages-install *methods:
    "{{ root }}/scripts/packages" install {{ methods }}

# Install missing Homebrew formulae and casks
brew-up:
    "{{ root }}/scripts/packages" install brew cask

# Re-link home/ and .config/ into ~
stow:
    "{{ root }}/scripts/stow"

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
