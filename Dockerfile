# Containerfile (or Dockerfile) for OpenLayers development environment
# -------------------------------------------------------------------------------
#
# Dev environment for OpenLayers development on AlmaLinux 9
# Based on AlmaLinux 9 with Node.js from AppStream
# Suitable for local development with mounted workspace
# -------------------------------------------------------------------------------
#
# Usage:
#   To build: 
#       docker build \
#         -t ol-dev-al9 .
#     OR with podman:
#       podman build \
#         -t ol-dev-al9 .
#
#   To run: 
#     docker run -it --rm -v $(pwd):/workspace -p 5173:5173 openlayers-dev
#     podman run -it --rm -v $(pwd):/workspace -p 5173:5173 openlayers-dev
#
#   Verify in the container:
#   Open a terminal in VS Code (attached to the running container) and run:
#     node -v
#     npm -v
#     tsc -v
#     ts-node -v
#
#   To start the dev server:
#     cd /workspace
#     npm install
#     npm run dev -- --host
#
#  Access the dev server from your host at:
#    http://localhost:5173
# -------------------------------------------------------------------------------
#
#  Customization:
#  - Adjust NODEJS_STREAM arg to select Node.js version from AppStream
#  - Modify USERNAME, USER_UID, USER_GID args to match your host user
#    for proper file ownership in mounted workspace
# -------------------------------------------------------------------------------


FROM almalinux:9 AS base


# ---- Configurable args (match your host UID/GID for file ownership) ----
ARG NODEJS_STREAM=20

# ---- System + Node.js (AppStream module) ----
# Available streams on EL9 typically include 18 and 20. Default to 20.

RUN dnf -y module reset nodejs && \
    dnf -y module enable nodejs:${NODEJS_STREAM} && \
    dnf update -y && \
    dnf install -y \
        git \
        make \
        gcc-c++ \
        openssl-devel openssh-clients

RUN dnf install -y \
        bash sudo shadow-utils findutils which \
        python3-pip \
        curl-devel wget tar unzip less nano iproute procps-ng

RUN dnf install -y \        
        nodejs npm  && \
    dnf -y clean all && \
    rm -rf /var/cache/dnf

# # ---- Create non-root user with sudo (no password) ----
# RUN groupadd --gid ${USER_GID} ${USERNAME} \
#     && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME} \
#     && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >/etc/sudoers.d/90-${USERNAME} \
#     && chmod 0440 /etc/sudoers.d/90-${USERNAME}

# ---- Workspace & npm globals for user ----
ENV WORKSPACE=/workspace
# RUN mkdir -p ${WORKSPACE} \
#     && chown ${USERNAME}:${USERNAME} ${WORKSPACE} \
#     && chmod 777 ${WORKSPACE}

USER root
# ENV NPM_CONFIG_PREFIX=/home/${USERNAME}/.npm-global
# ENV PATH=/home/${USERNAME}/.npm-global/bin:${PATH}
# WORKDIR ${WORKSPACE}

# ---- Typescript toolchain globally available ----
# (Keeps ad-hoc tsc/ts-node use easy; your project can still pin its own versions)
RUN npm i -g typescript ts-node ts-node-dev @types/node rimraf 


# Optional: popular CLIs (comment out if you prefer only local deps)
# RUN npm i -g yarn pnpm

# ---- Dev server defaults ----
ENV HOST=0.0.0.0
EXPOSE 5173

# ---- Dev server start (uncomment to enable) ----
# Useful for containerized dev servers binding to all interfaces
ENV HOST=0.0.0.0
ENV PORT=5173

# ---- Interactive bash shell (default) ----
CMD ["bash", "-l"]

# ---- Keep container alive for interactive sessions ----
# CMD ["bash", "-lc", "sleep infinity"]


# Start dev server (hot reload)
# CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0", "--port", "5173"]
# To build for production, use: docker build -t myapp:prod -f Dockerfile.prod .


# ---- EOF ----