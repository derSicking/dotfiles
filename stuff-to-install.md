# Stuff to install

These dotfiles contain configuration and setup for and rely on specific tools
that need to be installed outside of (i.e. before) the installation of the
dotfiles.

- git
- wget
- zsh
- tmux
- fzf
- neovim
- eza
- docker
- nodejs
- npm
- rustup
- ripgrep
- unzip
- bat
- htop
- jq
- cliphist
- flameshot
- yt-dlp
- wf-recorder
- gtk-layer-shell and python3-gobject
- tesseract (with the `eng` and `deu` language packs)
- herdr
- OpenTabletDriver

`herdr` is not a distro package. Install it with:

```sh
curl -fsSL https://herdr.dev/install.sh | sh
```

`OpenTabletDriver` drives the INTEY NY-BG14 graphics tablet. Install the `.rpm`
from its [GitHub releases](https://github.com/OpenTabletDriver/OpenTabletDriver/releases)
with `dnf`, then add the device rule for the tablet and start the driver:

```sh
sudo install -m 644 -o root -g root 70-intey-ny-bg14.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules && sudo udevadm trigger
systemctl --user enable --now opentabletdriver.service
```
