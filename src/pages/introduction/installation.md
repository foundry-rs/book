---
description: Install Foundry using foundryup, precompiled binaries, or build from source.
---

## Installation

Foundry is installed using **foundryup**, the official installer and version manager.

::::steps

### Install foundryup

```bash
$ curl -L https://foundry.paradigm.xyz | bash
```

### Restart your terminal

Or run `source ~/.bashrc` / `source ~/.zshrc`.

### Install Foundry

```bash
$ foundryup
```

::::

This installs the latest stable versions of `forge`, `cast`, `anvil`, and `chisel`.

:::tip
By default, if neither `FOUNDRY_DIR` nor `XDG_CONFIG_HOME` is set, Foundry is installed to `~/.foundry`. If `XDG_CONFIG_HOME` is set, it defaults to `$XDG_CONFIG_HOME/.foundry`. You can override both defaults by setting the `FOUNDRY_DIR` environment variable before running `foundryup`. For details on the directory layout and environment variables, see the [Config Reference Overview](/config/reference/overview#directory-layout).
:::

### Windows

The steps above also work in [Git Bash](https://gitforwindows.org/) and [WSL](https://learn.microsoft.com/en-us/windows/wsl/install). In PowerShell, download foundryup, add it to your `Path` and run it:

```powershell
$bin = "$env:USERPROFILE\.foundry\bin"
New-Item -ItemType Directory -Force -Path $bin | Out-Null
Invoke-WebRequest https://github.com/foundry-rs/foundryup/releases/latest/download/foundryup_win32_amd64.exe -OutFile "$bin\foundryup.exe"
[Environment]::SetEnvironmentVariable('Path', "$bin;" + [Environment]::GetEnvironmentVariable('Path', 'User'), 'User')
$env:Path = "$bin;$env:Path"
foundryup
```

New terminals find `foundryup`, `forge`, `cast`, `anvil` and `chisel`, in PowerShell and in Command Prompt. `forge init` and `forge install` also need [Git](https://git-scm.com/downloads/win) on your `Path`.

:::note
If installation fails, see [Troubleshooting](/help/troubleshooting) for common fixes.
:::

## Updating

Run `foundryup` anytime to update to the latest stable release:

```bash
$ foundryup
```

## Installing specific versions

```bash [Install the nightly build]
$ foundryup --install nightly
```

```bash [Install a specific version]
$ foundryup --install 1.0.0
```

```bash [Install a specific nightly build]
$ foundryup --install nightly-abc1234
```

```bash [Install from a branch]
$ foundryup --branch master
```

## Tempo support

Tempo support ships in the main Foundry release as of v1.7.0. Install the normal toolchain:

```bash
$ foundryup
```

The old `foundryup -n tempo` / `foundryup --network tempo` flow is deprecated and ignored.

See the [Tempo guide](/guides/tempo) for project setup and [Signing and paying on Tempo](/guides/tempo-signing) for paid RPC configuration.

## Binary verification

`foundryup` automatically checks downloaded binaries' SHA-256 hashes against the release's GitHub attestation.

See [Verifying Releases](/introduction/verifying-releases) for what this check covers and how to verify signed build provenance for binaries, release archives, and Docker images.

## Alternative installation methods

:::note
Foundry no longer publishes npm packages for `forge`, `cast`, `anvil`, or `chisel`. Use `foundryup`, GitHub releases, Docker, or build from source instead.
:::

### Precompiled binaries

Download binaries directly from the [GitHub releases page](https://github.com/foundry-rs/foundry/releases). Extract and add them to your `PATH`.

### Building from source

Requires [Rust](https://rustup.rs/) (latest stable). On Windows, also requires [Visual Studio](https://visualstudio.microsoft.com/downloads/) with the "Desktop Development With C++" workload.

```bash [Update Rust]
$ rustup update stable
```

```bash [Install from GitHub]
$ cargo install --git https://github.com/foundry-rs/foundry --profile release --locked forge cast chisel anvil solar
```

Or build from a local clone:

```bash
$ git clone https://github.com/foundry-rs/foundry.git
$ cd foundry
$ cargo install --path ./crates/forge --profile release --locked
$ cargo install --path ./crates/cast --profile release --locked
$ cargo install --path ./crates/anvil --profile release --locked
$ cargo install --path ./crates/chisel --profile release --locked
$ cargo install --path ./crates/solar --profile release --locked
```

The `solar` package in the Foundry workspace builds the Solar compiler distributed with Foundry. The compiler's source is maintained in the separate [Solar repository](https://github.com/paradigmxyz/solar).

You can also use foundryup to build from source:

```bash
$ foundryup --branch master
$ foundryup --path /path/to/foundry
```

### Docker

```bash
$ docker pull ghcr.io/foundry-rs/foundry:latest
```

See the [Docker guide](/guides/docker) for running commands in the container and for [dev containers and GitHub Codespaces](/guides/docker#dev-containers-and-github-codespaces).

Or build locally from the [repository](https://github.com/foundry-rs/foundry):

```bash
$ docker build -t foundry .
```

:::note
Some systems (including Apple Silicon) may have issues building the Docker image locally.
:::

### CI/CD

See the [CI integration guide](/config/ci) for GitHub Actions and other CI platforms.

## Uninstalling

Foundry stores all files in `~/.foundry`. To uninstall:

::::steps

### Back up keystores

The `.foundry` directory may contain keystores with private keys.

### Remove the directory

```bash
$ rm -rf ~/.foundry
```

### Remove PATH entry

Edit your shell config (`.bashrc`, `.zshrc`, etc.) and remove the Foundry PATH line.

::::
