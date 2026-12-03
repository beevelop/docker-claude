# beevelop/claude

A container for [Claude Code Remote Control](https://code.claude.com/docs/en/remote-control) on a remote development machine. It includes Claude Code, Node.js 24 LTS, Python 3, Git, and common build tools on Ubuntu 26.04 LTS. Images are published for `linux/amd64` and `linux/arm64`.

## Start a session

A supported Claude subscription with Remote Control enabled is required. Start the first session with a terminal and the two named volumes below.

```sh
docker run --rm -it \
  --name claude \
  --mount source=claude_config,target=/home/developer/.claude \
  --mount source=claude_workspace,target=/workspace \
  beevelop/claude:latest
```

Follow the browser sign-in URL from `claude auth login`, then review the workspace trust and Remote Control prompts in the terminal. Open the session URL that Claude Code prints. The configuration volume retains the login and trust decision. To run in the background after setup, use `-dit --restart unless-stopped` in place of `--rm -it`. Use `docker attach claude` to return to the terminal and Docker's `Ctrl+P Ctrl+Q` sequence to detach.

The image runs as the `developer` user. Give that user write access to any bind-mounted workspace or configuration directory. Install additional system packages when building a derived image, then switch back to `USER developer`.

## Clone a repository on first start

Set `GIT_REPO` to clone into an empty `/workspace`. For a private GitHub repository, mount a repo-scoped SSH key readable by the container user and point `DEPLOY_KEY_FILE` at it. GitHub host keys are verified against the [published fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints).

```sh
docker run --rm -it \
  --mount source=claude_config,target=/home/developer/.claude \
  --mount source=claude_workspace,target=/workspace \
  --mount "type=bind,source=$PWD/deploy_key,target=/run/secrets/deploy_key,readonly" \
  -e DEPLOY_KEY_FILE=/run/secrets/deploy_key \
  -e GIT_REPO=git@github.com:your-org/your-repo.git \
  beevelop/claude:latest
```

| Variable | Purpose |
| --- | --- |
| `DEPLOY_KEY_FILE` | Path to a mounted SSH private key. |
| `DEPLOY_KEY_B64` | Existing base64 key option. Prefer a mounted file to keep the value out of Docker environment metadata. |
| `GIT_REPO` | Repository URL to clone into the empty workspace. |
| `GIT_BRANCH` | Optional branch to clone. |
| `GIT_USER_NAME`, `GIT_USER_EMAIL` | Optional Git commit identity. |
| `INIT_COMMAND` | Optional shell command run once per configuration volume. |
| `CLAUDE_PERMISSION_MODE` | Starting [permission mode](https://code.claude.com/docs/en/permission-modes). Defaults to `acceptEdits`. |
| `CLAUDE_SESSION_NAME` | Optional session title visible on Claude. |
| `CLAUDE_EXTRA_ARGS` | Additional space-delimited Remote Control options. |

Use the same persisted configuration and workspace directories when upgrading an existing deployment. If the CLI prompts for authentication or trust after an upgrade, attach a terminal and complete those prompts. For Compose, set `tty: true` and `stdin_open: true`.

## Build and verify

```sh
docker build --check .
docker build -t beevelop/claude:local .
docker run --rm beevelop/claude:local --version
```

The Dockerfile pins the Claude Code release and verifies the native binary against Anthropic's release manifest. To try the current vendor channel locally, pass `--build-arg CLAUDE_CODE_VERSION=stable` or `latest` and build with `--no-cache`. Update the deployed CLI by rebuilding or pulling the image.

## All Docker images

| Badge | Pulls | Build Status | Release Date | Release |
| --- | --- | --- | --- | --- |
| [![beevelop/base](https://img.shields.io/badge/beevelop%2Fbase-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-base) | [![beevelop/base Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/base.svg?style=flat-square)](https://hub.docker.com/r/beevelop/base) | [![beevelop/base build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-base/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-base/actions/workflows/docker.yml) | [![beevelop/base release date](https://img.shields.io/github/release-date/beevelop/docker-base?style=flat-square)](https://github.com/beevelop/docker-base/releases/latest) | [![beevelop/base latest release](https://img.shields.io/github/v/release/beevelop/docker-base?style=flat-square)](https://github.com/beevelop/docker-base/releases/latest) |
| [![beevelop/java](https://img.shields.io/badge/beevelop%2Fjava-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-java) | [![beevelop/java Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/java.svg?style=flat-square)](https://hub.docker.com/r/beevelop/java) | [![beevelop/java build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-java/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-java/actions/workflows/docker.yml) | [![beevelop/java release date](https://img.shields.io/github/release-date/beevelop/docker-java?style=flat-square)](https://github.com/beevelop/docker-java/releases/latest) | [![beevelop/java latest release](https://img.shields.io/github/v/release/beevelop/docker-java?style=flat-square)](https://github.com/beevelop/docker-java/releases/latest) |
| [![beevelop/android](https://img.shields.io/badge/beevelop%2Fandroid-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android) | [![beevelop/android Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/android.svg?style=flat-square)](https://hub.docker.com/r/beevelop/android) | [![beevelop/android build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-android/actions/workflows/docker.yml) | [![beevelop/android release date](https://img.shields.io/github/release-date/beevelop/docker-android?style=flat-square)](https://github.com/beevelop/docker-android/releases/latest) | [![beevelop/android latest release](https://img.shields.io/github/v/release/beevelop/docker-android?style=flat-square)](https://github.com/beevelop/docker-android/releases/latest) |
| [![beevelop/android-nodejs](https://img.shields.io/badge/beevelop%2Fandroid--nodejs-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android-nodejs) | [![beevelop/android-nodejs Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/android-nodejs.svg?style=flat-square)](https://hub.docker.com/r/beevelop/android-nodejs) | [![beevelop/android-nodejs build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android-nodejs/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-android-nodejs/actions/workflows/docker.yml) | [![beevelop/android-nodejs release date](https://img.shields.io/github/release-date/beevelop/docker-android-nodejs?style=flat-square)](https://github.com/beevelop/docker-android-nodejs/releases/latest) | [![beevelop/android-nodejs latest release](https://img.shields.io/github/v/release/beevelop/docker-android-nodejs?style=flat-square)](https://github.com/beevelop/docker-android-nodejs/releases/latest) |
| [![beevelop/cordova](https://img.shields.io/badge/beevelop%2Fcordova-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-cordova) | [![beevelop/cordova Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/cordova.svg?style=flat-square)](https://hub.docker.com/r/beevelop/cordova) | [![beevelop/cordova build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-cordova/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-cordova/actions/workflows/docker.yml) | [![beevelop/cordova release date](https://img.shields.io/github/release-date/beevelop/docker-cordova?style=flat-square)](https://github.com/beevelop/docker-cordova/releases/latest) | [![beevelop/cordova latest release](https://img.shields.io/github/v/release/beevelop/docker-cordova?style=flat-square)](https://github.com/beevelop/docker-cordova/releases/latest) |
| [![beevelop/ionic](https://img.shields.io/badge/beevelop%2Fionic-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-ionic) | [![beevelop/ionic Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/ionic.svg?style=flat-square)](https://hub.docker.com/r/beevelop/ionic) | [![beevelop/ionic build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-ionic/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-ionic/actions/workflows/docker.yml) | [![beevelop/ionic release date](https://img.shields.io/github/release-date/beevelop/docker-ionic?style=flat-square)](https://github.com/beevelop/docker-ionic/releases/latest) | [![beevelop/ionic latest release](https://img.shields.io/github/v/release/beevelop/docker-ionic?style=flat-square)](https://github.com/beevelop/docker-ionic/releases/latest) |
| [![beevelop/nginx-basic-auth](https://img.shields.io/badge/beevelop%2Fnginx--basic--auth-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nginx-basic-auth) | [![beevelop/nginx-basic-auth Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nginx-basic-auth.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nginx-basic-auth) | [![beevelop/nginx-basic-auth build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-nginx-basic-auth/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/actions/workflows/docker.yml) | [![beevelop/nginx-basic-auth release date](https://img.shields.io/github/release-date/beevelop/docker-nginx-basic-auth?style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/releases/latest) | [![beevelop/nginx-basic-auth latest release](https://img.shields.io/github/v/release/beevelop/docker-nginx-basic-auth?style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/releases/latest) |
| [![beevelop/claude](https://img.shields.io/badge/beevelop%2Fclaude-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-claude) | [![beevelop/claude Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/claude.svg?style=flat-square)](https://hub.docker.com/r/beevelop/claude) | [![beevelop/claude build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-claude/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-claude/actions/workflows/docker.yml) | — | — |
| [![beevelop/nodejs](https://img.shields.io/badge/beevelop%2Fnodejs-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nodejs) | [![beevelop/nodejs Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nodejs.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nodejs) | — | [![beevelop/nodejs release date](https://img.shields.io/github/release-date/beevelop/docker-nodejs?style=flat-square)](https://github.com/beevelop/docker-nodejs/releases/latest) | [![beevelop/nodejs latest release](https://img.shields.io/github/v/release/beevelop/docker-nodejs?style=flat-square)](https://github.com/beevelop/docker-nodejs/releases/latest) |
| [![beevelop/nodejs-python](https://img.shields.io/badge/beevelop%2Fnodejs--python-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nodejs-python) | [![beevelop/nodejs-python Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nodejs-python.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nodejs-python) | — | [![beevelop/nodejs-python release date](https://img.shields.io/github/release-date/beevelop/docker-nodejs-python?style=flat-square)](https://github.com/beevelop/docker-nodejs-python/releases/latest) | [![beevelop/nodejs-python latest release](https://img.shields.io/github/v/release/beevelop/docker-nodejs-python?style=flat-square)](https://github.com/beevelop/docker-nodejs-python/releases/latest) |
| [![beevelop/uniqush](https://img.shields.io/badge/beevelop%2Funiqush-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-uniqush) | [![beevelop/uniqush Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/uniqush.svg?style=flat-square)](https://hub.docker.com/r/beevelop/uniqush) | — | [![beevelop/uniqush release date](https://img.shields.io/github/release-date/beevelop/docker-uniqush?style=flat-square)](https://github.com/beevelop/docker-uniqush/releases/latest) | [![beevelop/uniqush latest release](https://img.shields.io/github/v/release/beevelop/docker-uniqush?style=flat-square)](https://github.com/beevelop/docker-uniqush/releases/latest) |
| [![beevelop/shields](https://img.shields.io/badge/beevelop%2Fshields-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-shields) | [![beevelop/shields Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/shields.svg?style=flat-square)](https://hub.docker.com/r/beevelop/shields) | — | — | — |
| [![beevelop/directus](https://img.shields.io/badge/beevelop%2Fdirectus-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-directus) | — | Archived | [![beevelop/directus release date](https://img.shields.io/github/release-date/beevelop/docker-directus?style=flat-square)](https://github.com/beevelop/docker-directus/releases/latest) | [![beevelop/directus latest release](https://img.shields.io/github/v/release/beevelop/docker-directus?style=flat-square)](https://github.com/beevelop/docker-directus/releases/latest) |
| [![beevelop/taiga-back](https://img.shields.io/badge/beevelop%2Ftaiga--back-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-taiga-back) | — | Archived | [![beevelop/taiga-back release date](https://img.shields.io/github/release-date/beevelop/docker-taiga-back?style=flat-square)](https://github.com/beevelop/docker-taiga-back/releases/latest) | [![beevelop/taiga-back latest release](https://img.shields.io/github/v/release/beevelop/docker-taiga-back?style=flat-square)](https://github.com/beevelop/docker-taiga-back/releases/latest) |

[MIT license](LICENSE)
