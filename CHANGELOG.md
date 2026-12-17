# Changelog

Notable changes to the ApplicationHub JupyterLab container image.
Release history is based on Git tags; the unreleased section lists changes not
released yet.

## [Unreleased]

## [1.5.0] - 2026-12-17

### Changed

- **Breaking:** run `jovyan` as UID 1001 (GID 100 unchanged), the same user as
  `pde-code-server`. The Jupyter base image creates `jovyan` as UID 1000; the
  image now changes it at build time and re-owns `/home/jovyan`. `/opt/conda`
  keeps its base-image owner and stays writable through the `users` group.
  `NB_UID` is set to 1001. Run the main and init containers as UID 1001;
  workspaces written as UID 1000 must be chowned to 1001. With UID 1001 the
  user resolves without the startup `/etc/passwd` rewrite, so it no longer
  depends on the root group. Any future change of this UID is a breaking change.
- Check at build time that UID 1001 resolves to `jovyan` with GID 100, owns
  `/home/jovyan` and keeps the subordinate ID ranges used by rootless Podman.

### Fixed

- Install `passt`, which provides `pasta`, the default rootless network for
  Podman 5. Without it, `podman run` failed with "could not find pasta" unless
  the network was set to `host` or `slirp4netns`.

## [1.4.0] - 2026-12-03

### Added

- Nextcloud synchronization at Jupyter startup, with files stored in
  `/home/jovyan/drive` and exposed through `/workspace/drive`.
- SSO/OAuth2 token support through the JupyterHub refresh-token service, with
  `NEXTCLOUD_ACCESS_TOKEN` as a fallback.
- Configurable synchronization interval, retry backoff, and timeout through
  `NC_SYNC_INTERVAL`, `NC_SYNC_BACKOFF`, and `NC_SYNC_TIMEOUT`.
- Pull request image builds and vulnerability scans, with SPDX SBOM artifacts
  retained for seven days.

### Changed

- Updated the Jupyter base image from Python 3.12 to Python 3.13.
- Pinned directly installed Python packages, including AWS CLI, the endpoint
  plugin, JupyterHub native proxy, Bash kernel, tomlq, uv, cwltool, and cwltest.
- Updated yq from 4.45.1 to 4.53.3.
- Installed Nextcloud command-line client packages at version
  `3.11.0-1.1build4` from the Ubuntu 24.04 archive.
- Configured Jupyter to allow all origins and iframe ancestors.
- Replaced Kaniko image builds with Docker Buildx while retaining Skopeo
  publication to GHCR. Pull request builds do not publish images.
- Pinned CI runners to Ubuntu 24.04 and explicitly installed yq 4.45.1 in CI.
- Updated Trivy from 0.50.2 to 0.74.0; vulnerability scans remain report-only.
- Set default workflow permissions to read-only repository access, with package
  write access scoped to the build and publish job.
- Documented image maintenance and compatibility validation expectations.

### Fixed

- Isolated Calrissian in `/opt/calrissian-venv`, installed from commit
  `a95d87dd213d51b11faea7c6def4ced46d466a4a`, so its dependencies resolve
  independently of the notebook's CWL tools, with a build-time dependency check
  for Calrissian.
- Added workspace and symlink checks before starting Nextcloud synchronization.
- Excluded `eodata` and its contents from Nextcloud synchronization.

## [1.3.0] - 2026-01-21

First tagged release in this repository. This entry summarizes the image and
build capabilities accumulated up to that tag.

### Added

- ApplicationHub JupyterLab image based on the Jupyter Python 3.12 base image.
- Git, Podman with a `docker` compatibility symlink, AWS CLI and its endpoint
  plugin, and a Bash kernel.
- Kubernetes and workflow development tools, including kubectl, Task, Skaffold,
  ORAS, Calrissian, cwltool, cwltest, uv, Hatch, yq, and jq.
- GHCR image publication with `latest-dev` for `develop`, `latest` for `main`,
  and versioned image tags for `vX.Y.Z` Git tags.
- Container vulnerability scanning and SPDX SBOM generation in CI.
- README documentation describing the image registry and tagging strategy.

[Unreleased]: https://github.com/EOEPCA/iat-jupyterlab/compare/v1.5.0...HEAD
[1.5.0]: https://github.com/EOEPCA/iat-jupyterlab/compare/v1.4.0...v1.5.0
[1.4.0]: https://github.com/EOEPCA/iat-jupyterlab/compare/v1.3.0...v1.4.0
[1.3.0]: https://github.com/EOEPCA/iat-jupyterlab/releases/tag/v1.3.0
