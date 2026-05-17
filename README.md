# My doctorate project

This is a repository for my doctorate research. My main goal is to make things as much reproducible as I can. That's why I'm using Nix.

## Vendored sources

The following directories are vendored copies of upstream projects. Their original `.git/` directories have been removed. Modifications live in this repo's history.

| Directory | Upstream | Version pinned |
|---|---|---|
| `simgrid/` | https://framagit.org/simgrid/simgrid | v4.0 |
| `batsim/` | https://framagit.org/batsim/batsim | v4.2.1 |
| `batsched/` | https://framagit.org/batsim/batsched | v1.4.0 |

At time of vendoring these were exact copies of the tagged releases above.

## Build

Everything is built through the Nix flake:

```
nix build .#simgrid
nix build .#batsched
nix build .#batsim
```

`nix develop` drops you into a shell with all three on `PATH`.

## Notes

- `batsim` is wired to use the **local** `simgrid` package (`inherit simgrid` in `flake.nix`), not an upstream release. Modifying `simgrid/` and rebuilding `.#batsim` is the intended workflow.
- Test execution (`doCheck`) is disabled on macOS.
- `nix flake check` evaluates all of `nur-kapack` and currently fails on unrelated kapack packages. Use direct `nix build .#<pkg>` instead.
