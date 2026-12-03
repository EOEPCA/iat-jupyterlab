FROM quay.io/jupyter/base-notebook:python-3.13

USER root
ENV DEBIAN_FRONTEND=noninteractive

# -------------------------------------------------------------------
# System packages (including podman from Debian repos)
# -------------------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    nano \
    net-tools \
    sudo \
    wget \
    graphviz \
    file \
    tree \
    nodejs \
    npm \
    podman \
    uidmap \
    slirp4netns \
    fuse-overlayfs \
  && rm -rf /var/lib/apt/lists/*

# Keep the requested Nextcloud client release from Ubuntu 24.04 while using
# the Python 3.13 base image, which currently tracks Ubuntu 26.04.
RUN printf '%s\n' 'deb http://archive.ubuntu.com/ubuntu noble main universe' \
      > /etc/apt/sources.list.d/noble-nextcloud.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      nextcloud-desktop-cmd=3.11.0-1.1build4 \
      libnextcloudsync0t64=3.11.0-1.1build4 \
      nextcloud-desktop-common=3.11.0-1.1build4 \
      nextcloud-desktop-l10n=3.11.0-1.1build4 \
 && rm /etc/apt/sources.list.d/noble-nextcloud.list \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# For tools that try to invoke "docker" (e.g., some CWL setups)
RUN ln -sf /usr/bin/podman /usr/local/bin/docker

# -------------------------------------------------------------------
# Kubernetes / Dev tooling (pinned)
# -------------------------------------------------------------------
ARG KUBECTL_VERSION=v1.29.3
RUN curl -fsSL \
    "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl" \
    -o /usr/local/bin/kubectl && chmod +x /usr/local/bin/kubectl

ARG TASK_VERSION=v3.41.0
RUN curl -fsSL \
    "https://github.com/go-task/task/releases/download/${TASK_VERSION}/task_linux_amd64.tar.gz" \
    | tar -xz -C /usr/local/bin task && chmod +x /usr/local/bin/task

ARG SKAFFOLD_VERSION=2.17.1
RUN curl -fsSL \
    "https://storage.googleapis.com/skaffold/releases/v${SKAFFOLD_VERSION}/skaffold-linux-amd64" \
    -o /usr/local/bin/skaffold && chmod +x /usr/local/bin/skaffold

ARG ORAS_VERSION=1.3.0
RUN curl -fsSL \
    "https://github.com/oras-project/oras/releases/download/v${ORAS_VERSION}/oras_${ORAS_VERSION}_linux_amd64.tar.gz" \
    | tar -xz -C /usr/local/bin oras && chmod +x /usr/local/bin/oras

# -------------------------------------------------------------------
# Python tooling
# -------------------------------------------------------------------
ARG CALRISSIAN_VERSION=0.18.1
RUN pip install --no-cache-dir \
    awscli==1.46.3 \
    awscli-plugin-endpoint==0.4 \
    jhsingle-native-proxy==0.8.3 \
    bash_kernel==0.10.0 \
    tomlq==0.1.0 \
    uv==0.13.9 \
    cwltool==3.1.20240708091337 \
    cwltest==2.7.20261106145043 \
    "calrissian==${CALRISSIAN_VERSION}" \
 && python -m bash_kernel.install

# Fix: pre-import ipykernel.debugger before kernel threads start.
RUN printf 'try:\n    import ipykernel.debugger\nexcept Exception:\n    pass\n' \
    > /opt/conda/lib/python3.12/sitecustomize.py

# -------------------------------------------------------------------
# hatch
# -------------------------------------------------------------------
ARG HATCH_VERSION=1.16.2
RUN curl -fsSL \
    "https://github.com/pypa/hatch/releases/download/hatch-v${HATCH_VERSION}/hatch-x86_64-unknown-linux-gnu.tar.gz" \
    | tar -xz -C /usr/local/bin hatch && chmod +x /usr/local/bin/hatch

# -------------------------------------------------------------------
# yq / jq
# -------------------------------------------------------------------
ARG YQ_VERSION=v4.53.3
RUN curl -fsSL \
    "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_amd64" \
    -o /usr/local/bin/yq && chmod +x /usr/local/bin/yq

ARG JQ_VERSION=jq-1.8.1
RUN curl -fsSL \
    "https://github.com/jqlang/jq/releases/download/${JQ_VERSION}/jq-linux-amd64" \
    -o /usr/local/bin/jq && chmod +x /usr/local/bin/jq

COPY nc-sync /usr/local/bin/nc-sync
RUN chmod 755 /usr/local/bin/nc-sync

COPY jupyter_server_config.py /etc/jupyter/jupyter_server_config.py
RUN chmod 644 /etc/jupyter/jupyter_server_config.py

# -------------------------------------------------------------------
# Startup helper: copy /opt/notebooks/*.ipynb to ~/drive at first launch.
# Child images add their notebooks via COPY ... /opt/notebooks/.
# -------------------------------------------------------------------
RUN mkdir -p /usr/local/bin/start-notebook.d
COPY scripts/copy-notebooks.sh /usr/local/bin/start-notebook.d/copy-notebooks.sh
RUN chmod +x /usr/local/bin/start-notebook.d/copy-notebooks.sh

USER ${NB_USER}
