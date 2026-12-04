# syntax=docker/dockerfile:1
# check=error=true
FROM node:24.23.0-trixie-slim@sha256:83079001d4ca6bf276035aa1c7b819b9542fc87a858a4fdc52ccc014bbf92143 AS node

# Port npm 11.21.3's archive calls until Node ships npm with tar 8 support.
RUN --mount=type=bind,source=patches/npm-11.21.3-tar-8.patch,target=/tmp/npm-tar.patch \
    set -eu; \
    test "$(npm --version)" = 11.21.3; \
    npm_dir=/usr/local/lib/node_modules/npm; \
    npm_tar_dir="$npm_dir/node_modules/tar"; \
    test "$(node -p "require('$npm_tar_dir/package.json').version")" = 7.5.22; \
    tmp_dir="$(mktemp -d)"; \
    trap 'rm -rf "$tmp_dir"' EXIT; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl patch; \
    rm -rf /var/lib/apt/lists/*; \
    curl --fail --silent --show-error --location --retry 3 \
        https://registry.npmjs.org/tar/-/tar-8.1.2.tgz \
        --output "$tmp_dir/npm-tar.tgz"; \
    printf '%s  %s\n' cb37600ca3ea445944601b532553fdd614f6cf24f069d4730002e519c7261a1358b9c576889c928502d3752021fd863d79f2e68cd8e492db2f03085583a4a27f "$tmp_dir/npm-tar.tgz" | sha512sum --check --strict; \
    patch --batch --forward --fuzz=0 -p1 -d "$npm_dir" < /tmp/npm-tar.patch; \
    rm -rf "$npm_tar_dir"; \
    mkdir "$npm_tar_dir"; \
    tar -xzf "$tmp_dir/npm-tar.tgz" -C "$npm_tar_dir" --strip-components=1 --no-same-owner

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
