# Spotube on Flathub

Flatpak packaging for [Spotube](https://spotube.cc), published on Flathub as
[`org.spotube.spotube`](https://flathub.org/apps/org.spotube.spotube).

## About Spotube

Spotube is a cross-platform, extensible, open-source music streaming platform. Bring your own music
metadata, playlists and audio sources through plugins made by the community, or write your own.

- Plugin powered: supports any platform or custom music service
- Downloadable tracks with tagged metadata
- Time-synced lyrics regardless of plugin support
- No telemetry, diagnostics or user data collection
- Local playback control (not server side)
- Native performance (a GraalVM native image, built with Compose Multiplatform)

Source: <https://github.com/team-spotube/spotube> · Website: <https://spotube.cc> ·
License: AGPL-3.0-or-later

## Building

### Prerequisites

- `flatpak` and the Flathub remote
- `flatpak-builder` (distro package or `org.flatpak.Builder`)
- the GNOME 51 runtime and SDK

`make deps` installs everything except `flatpak-builder` itself and `flatpak` (both from your distro).
Then, equivalently to the manual steps:

```sh
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.gnome.Platform//51 org.gnome.Sdk//51
```

### Build and run

```sh
make install   # build and install for the current user
make run       # launch it
```

Or without make:

```sh
flatpak-builder --force-clean --user --install --install-deps-from=flathub build org.spotube.spotube.yml
flatpak run org.spotube.spotube
```

Other builds: `make build` (no install), `make bundle` (single-file `org.spotube.spotube.flatpak`),
`make run-shell` (shell inside the built sandbox). Set `ARCH=aarch64` to cross-build (needs qemu binfmt).

## Linting

Flathub's CI runs [`flatpak-builder-lint`](https://github.com/flathub-infra/flatpak-builder-lint); run it
before opening a PR. It is available as the `org.flatpak.Builder` Flatpak.

```sh
make lint-manifest   # manifest only, fast
make lint-repo       # builds ./repo, then lints permissions, appstream, icons, etc.
make lint            # both
make lint-appstream  # metainfo file only
```

Fix every error. Warnings and exceptions must be justified in the Flathub PR (exceptions are requested in
[flathub-infra/flatpak-builder-lint](https://github.com/flathub-infra/flatpak-builder-lint)).

## Updating the app

Sources carry `x-checker-data`, so Flathub's bot opens update PRs automatically. To do it locally:

```sh
make check-updates    # report newer releases
make update-sources   # rewrite url/sha256 in the manifest
make lint && make install   # verify, then commit
```

## Other targets

`make help` lists all targets. `make clean` removes build output; `make distclean` also removes the
`.flatpak-builder` cache.
