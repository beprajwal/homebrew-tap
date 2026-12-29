# homebrew-tap

Homebrew tap for [Graze](https://github.com/beprajwal/graze), [editz](https://github.com/beprajwal/editz) and [Lore](https://github.com/beprajwal/lore). The editz source repository is private; its release
files (standalone binaries, `install.sh`) are published here by the editz release workflow. Graze releases are published in the Graze repository.

## Graze

A lightweight, fast and native database client written in Blood. Stupidly simple, no-nonsense and vimesque.

```sh
# macOS 15+, Apple Silicon
brew install --cask beprajwal/tap/graze
# Linux x86-64
brew install beprajwal/tap/graze-linux
```

Run `graze` to open the native window or `graze help` for CLI commands. [Release archives and checksums](https://github.com/beprajwal/graze/releases).

The [Graze updater](https://github.com/beprajwal/homebrew-tap/actions/workflows/update-graze.yml) runs hourly. It checks both archives against GitHub and the release checksums before updating either installer. To run it immediately, use `gh workflow run update-graze.yml -R beprajwal/homebrew-tap`.

## Lore

Lore is a local source-backed knowledge and decision history CLI. Its portable cask supports macOS and Linux on Intel and ARM:

```sh
brew install --cask beprajwal/tap/lore
lore --version
```

Or install its checksum-verified release binary without Homebrew:

```sh
curl -fsSL https://raw.githubusercontent.com/beprajwal/lore/main/scripts/install.sh | sh
```

Lore release archives and SHA256 checksums are published in [beprajwal/lore releases](https://github.com/beprajwal/lore/releases). See its [release process](https://github.com/beprajwal/lore/blob/main/docs/releases.md) for build and tap automation details.

## editz

```bash
brew install beprajwal/tap/editz
# or without Homebrew:
curl -fsSL https://raw.githubusercontent.com/beprajwal/homebrew-tap/main/install.sh | bash
```

Binaries: the platforms each release lists in its notes (`releases/download/editz-vX.Y.Z/editz-vX.Y.Z-<os>-<arch>.tar.gz`
with a `.sha256` next to each). On a platform without one, `install.sh` and `brew` stop with a clear message; use
`install.sh --uv` (the Python wheel) there.

editz needs a few tools Homebrew does not pull in for you:

- `brew install ffmpeg-full` on macOS for burned-in text (libass); distro ffmpeg usually has it
- a container runtime for the Insta360 SDK image: apple/container (`brew install container`, plus Rosetta), Docker
  Desktop / Colima / OrbStack, or docker/podman on Linux
- your own Insta360 SDK download for `editz build-image --vendor <dir>` (proprietary, not distributed)
- `editz fonts sync` for text overlay fonts

Then run `editz doctor`.

Binaries downloaded with a browser (not curl or Homebrew) get macOS's quarantine flag; clear it with
`xattr -dr com.apple.quarantine <dir>`.
