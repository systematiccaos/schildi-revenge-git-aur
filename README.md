# schildichat-revenge for Raspberry Pi (Arch Linux ARM, aarch64)

Automated `aarch64` builds of [SchildiChat Revenge](https://github.com/SchildiChat/schildi-revenge)
for Arch Linux ARM, e.g. on a Raspberry Pi 3/4/5 running the 64-bit image.

A GitHub Actions workflow (`.github/workflows/build.yml`) checks every 6 hours for a new upstream
release. For each new release it:

1. bumps `pkgver` in `PKGBUILD`,
2. builds the package with `makepkg` inside an Arch Linux ARM container on a native arm64 runner,
3. publishes the package as a GitHub release named after the upstream tag,
4. refreshes the rolling `repo` release, which works as a pacman repository,
5. commits the updated `PKGBUILD` and `.SRCINFO`.

You can also start a build by hand under *Actions → Build aarch64 package → Run workflow*, optionally
with a specific tag and/or `force` to rebuild.

## Install

### As a pacman repository (gets updates with `pacman -Syu`)

Add this to `/etc/pacman.conf`:

```ini
[schildichat-rpi]
SigLevel = Optional TrustAll
Server = https://github.com/systematiccaos/schildi-revenge-git-aur/releases/download/repo
```

Then:

```sh
sudo pacman -Sy schildichat-revenge
```

### Single package

Download `schildichat-revenge-<version>-1-aarch64.pkg.tar.zst` from the
[releases](https://github.com/systematiccaos/schildi-revenge-git-aur/releases), then run
`sudo pacman -U schildichat-revenge-*.pkg.tar.zst`.

### Build locally on the Pi

```sh
git clone https://github.com/systematiccaos/schildi-revenge-git-aur.git
cd schildi-revenge-git-aur
makepkg -si
```

The Rust SDK build needs a lot of RAM and takes a long time. On a Pi you'll want at least 8 GB of RAM or extra swap.

## Notes

- Packages aren't signed, so the repository uses `SigLevel = Optional TrustAll`.
- Only `aarch64` is built. 32-bit `armv7h` isn't supported.
