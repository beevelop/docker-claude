#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" != remote-control ]]; then
  exec claude "$@"
fi
shift

ssh_dir="$HOME/.ssh"
if [[ -n "${DEPLOY_KEY_FILE:-}" || -n "${DEPLOY_KEY_B64:-}" ]]; then
  install -d -m 0700 "$ssh_dir"
  (
    umask 077
    key_tmp="$(mktemp "$ssh_dir/deploy-key.XXXXXX")"
    trap 'rm -f -- "$key_tmp"' EXIT
    if [[ -n "${DEPLOY_KEY_FILE:-}" ]]; then
      cat -- "$DEPLOY_KEY_FILE" > "$key_tmp"
    else
      printf '%s' "$DEPLOY_KEY_B64" | base64 --decode > "$key_tmp"
    fi
    test -s "$key_tmp"
    mv -f -- "$key_tmp" "$ssh_dir/id_ed25519"
  )
fi
unset DEPLOY_KEY_B64

if [[ -n "${GIT_USER_NAME:-}" ]]; then
  git config --global user.name "$GIT_USER_NAME"
fi
if [[ -n "${GIT_USER_EMAIL:-}" ]]; then
  git config --global user.email "$GIT_USER_EMAIL"
fi

if [[ -n "${GIT_REPO:-}" && -z "$(ls -A /workspace)" ]]; then
  clone_args=(--single-branch)
  if [[ -n "${GIT_BRANCH:-}" ]]; then
    clone_args+=(--branch "$GIT_BRANCH")
  fi
  git clone "${clone_args[@]}" -- "$GIT_REPO" /workspace
fi

init_marker="$CLAUDE_CONFIG_DIR/.init_done"
if [[ -n "${INIT_COMMAND:-}" && ! -f "$init_marker" ]]; then
  bash -lc "$INIT_COMMAND"
  mkdir -p "$CLAUDE_CONFIG_DIR"
  touch "$init_marker"
fi

auth_method="$(claude auth status | jq -r '.authMethod // "none"' || true)"
case "$auth_method" in
  claude.ai) ;;
  none|"")
    if [[ ! -t 0 || ! -t 1 ]]; then
      echo "Claude Code login requires a terminal. Run this container with -it to sign in." >&2
      exit 1
    fi
    claude auth login
    ;;
  *)
    echo "Remote Control requires a Claude subscription login. Remove other Claude credentials before starting." >&2
    exit 1
    ;;
esac

launch_args=(remote-control --permission-mode "${CLAUDE_PERMISSION_MODE:-acceptEdits}")
if [[ -n "${CLAUDE_SESSION_NAME:-}" ]]; then
  launch_args+=(--name "$CLAUDE_SESSION_NAME")
fi
if [[ -n "${CLAUDE_EXTRA_ARGS:-}" ]]; then
  read -ra extra_args <<< "$CLAUDE_EXTRA_ARGS"
  launch_args+=("${extra_args[@]}")
fi
exec claude "${launch_args[@]}" "$@"
