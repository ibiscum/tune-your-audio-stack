# Changelog

## Unreleased

- Add a Shairport-Sync section overview with links and short descriptions for all Shairport-Sync sub-pages.
- Add an OS section overview with links and short descriptions for all OS sub-pages.
- Restore docs routing after section reorganization by fixing homepage/doc links and adding aliases for moved pages.
- Fix workspace application documentation navigation by correcting section links and prev/next chains.
- Fix broken Snapcast documentation navigation links and reconnect the adjacent OS page next-link.
- Fix the homepage "Get Started" button link so GitHub Pages project-site URLs resolve correctly.
- Normalize homepage feature-card doc links to project-site-safe relative paths with trailing slashes.
- Fix homepage feature-card links when the site is deployed under a subdirectory.
- Install ripgrep for manual GitHub Pages builds so include regeneration can run.
- Replace `regenerate-includes.sh` with `scripts/regenerate-includes.pl` and update docs/workflow references.
- Add `--prefix`, `--branch`, and `--tag` options to include regeneration for prefix/ref selection.
- Add `--repository/--repo` filtering and auto-detect modules from `go.mod` and `hugo.yaml`, with auto mode updating from branch `develop` and then pinning resolved versions.
