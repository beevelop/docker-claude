# syntax=docker/dockerfile:1
# check=error=true
FROM node:24.23.0-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143 AS node

FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS claude-download
ARG CLAUDE_CODE_VERSION=2.1.336
ARG TARGETARCH
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl jq zstd \
    && rm -rf /var/lib/apt/lists/*
RUN set -eu; \
    case "${TARGETARCH}" in \
      amd64) platform=linux-x64 ;; \
      arm64) platform=linux-arm64 ;; \
      *) echo "Unsupported Claude Code architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    releases=https://downloads.claude.ai/claude-code-releases; \
    version="${CLAUDE_CODE_VERSION}"; \
    case "${version}" in latest|stable) version="$(curl -fsSL --retry 3 "${releases}/${version}")" ;; esac; \
    printf '%s\n' "${version}" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'; \
    manifest="$(curl -fsSL --retry 3 "${releases}/${version}/manifest.zst.json")"; \
    checksum="$(printf '%s' "${manifest}" | jq -er --arg platform "${platform}" '.platforms[$platform].checksum | select(test("^[a-f0-9]{64}$"))')"; \
    curl -fsSL --retry 3 "${releases}/${version}/${platform}/claude.zst" -o /tmp/claude.zst; \
    printf '%s  %s\n' "${checksum}" /tmp/claude.zst | sha256sum --check; \
    zstd -d /tmp/claude.zst -o /usr/local/bin/claude; \
    chmod 0755 /usr/local/bin/claude; \
    rm /tmp/claude.zst

FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd AS runtime
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash build-essential ca-certificates curl fzf git htop jq less openssh-client procps \
        python3 python3-pip python3-venv ripgrep tree unzip wget xz-utils zsh \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --shell /bin/bash developer \
    && install -d -m 0755 -o developer -g developer /workspace /home/developer/.claude

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

COPY --from=claude-download /usr/local/bin/claude /usr/local/bin/claude
COPY github_known_hosts /etc/ssh/ssh_known_hosts
COPY --chmod=0755 entrypoint.sh /usr/local/bin/claude-entrypoint

ENV HOME=/home/developer \
    CLAUDE_CONFIG_DIR=/home/developer/.claude \
    DISABLE_AUTOUPDATER=1

WORKDIR /workspace
USER developer
ENTRYPOINT ["/usr/local/bin/claude-entrypoint"]
CMD ["remote-control"]
