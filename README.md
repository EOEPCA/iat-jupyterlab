# iat-jupyterlab

This repository contains a Dockerfile to build a JupyterLab image for the ApplicationHub.

## Container Image Strategy & Availability

This project publishes container images to GitHub Container Registry (GHCR) following a clear and deterministic tagging strategy aligned with the Git branching and release model.

### Image Registry

Images are published to:

```
ghcr.io/<repository-owner>/iat-jupyterlab
```

The registry owner corresponds to the GitHub repository owner (user or organization).

Images are built with Docker Buildx, scanned as a Docker archive, and published
with Skopeo. Pull requests run the same build and scan but cannot publish.

### Tagging Strategy

The image tag is derived automatically from the Git reference that triggered the build:


| Git reference    | Image tag    | Purpose                            |
| ---------------- | ------------ | ---------------------------------- |
| `develop` branch | `latest-dev` | Development and integration builds |
| `main` branch    | `latest`     | Stable branch builds               |
| Git tag `vX.Y.Z` | `X.Y.Z`      | Immutable release builds           |

## Image maintenance and validation

The image uses the Jupyter Ubuntu-based Python 3.13 image and pins separately
downloaded tools with Docker build arguments. Review base-image and tool updates
as pull requests and validate Jupyter startup, container tooling, and Nextcloud
integration before release. A Fedora migration is deferred until these
ApplicationHub behaviors are covered by compatibility checks.

Global Python tools installed by the Dockerfile are directly pinned. Calrissian
is installed from Git commit `a95d87dd213d51b11faea7c6def4ced46d466a4a` in
`/opt/calrissian-venv`, with its command exposed as `/usr/local/bin/calrissian`.
Its dependencies resolve independently of the notebook's global CWL tools and
are checked with `pip check` during the build. The commit pins Calrissian's
source; its transitive dependencies are not fully locked.

The pinned Nextcloud client is built for Ubuntu 24.04 and is installed from that
release's archive; verify package compatibility whenever the base image's Ubuntu
release changes.

Pull requests build and scan the image without publishing it, then retain an
SPDX SBOM for seven days. Trivy HIGH/CRITICAL findings are report-only and are
not a security certification. Monthly Dependabot updates check Docker base
images and GitHub Actions.
