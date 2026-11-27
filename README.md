# My Dotfiles and System config
Managed by [nix flakes](https://wiki.nixos.org/wiki/Flakes).

## File Tree:
```
dotfiles/
├── systems/
│   ├── desktop/
│   │   ├── configuration.nix
│   │   ├── hardware-configuration.nix
│   │   └── mount-hdd.nix
│   └── pihole/
│       ├── configuration.nix
│       └── hardware-configuration.nix
├── user/
│   ├── app/
│   │   ├── xmonad/
│   │   │   └── xmonad.hs
│   │   ├── nvim/
│   │   │   ├── ...
│   │   │   └── init.lua
│   │   ├── ghostty.nix
│   │   ├── ncspot.nix
│   │   ├── neovim.nix
│   │   ├── rofi.nix
│   │   ├── starship.toml
│   │   ├── tex.nix
│   │   ├── xmobar.nix
│   │   ├── xmonad.nix
│   │   ├── zathura.nix 
│   │   └── zsh.nix
│   ├── home.nix
│   └── identity.nix
├── README.md
├── install.sh
├── flake.lock
└── flake.nix
```
## Installation steps:
### 1. Clone repo
```bash
git clone https://github.com/SelahW/dotfiles ~/.config/dotfiles
cd ~/.config/dotfiles
```

### 2. Run Bootstrapper Script
Execute the file
```bash
./install.sh
```
to populate your username and architecture into `home.nix`.

> [!IMPORTANT]
> This installation will install symlinks pointing to the nix store and populate them in `~/.config`. By default, it will _not_ overwrite files, but it will back them up. If there are existing files (for example `~/.config/nvim/init.lua`) the build will back those up instead of failing.

> [!IMPORTANT]
> Do not run as root, and do not target the `.#theo-desktop` flake output. That is tailored to my system and will likely do weird things on yours.
