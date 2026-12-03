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

[MIT license](LICENSE)
