# Claude Code for Docker release notes

## v2026.12.2

This release packages Claude Code 2.1.336 as `beevelop/claude:v2026.12.2` for `linux/amd64` and `linux/arm64`. It updates the CLI from 2.1.335 in `v2026.12.1`. [Claude Code changelog](https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md)

Reuse your existing configuration and workspace volumes when upgrading. If Claude Code asks you to sign in or trust the workspace after the upgrade, attach a terminal and follow its prompts. [Deployment instructions](README.md#start-a-session)

After pulling the versioned image, verify the CLI with `docker run --rm beevelop/claude:v2026.12.2 --version`.
