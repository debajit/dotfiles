# Executes commands at login, before .zshrc. This file owns all PATH
# additions; `typeset -U path` in .zshenv keeps them unique, so
# re-sourcing this file is harmless.

# Personal scripts and binaries, ahead of the system paths so they take
# precedence over same-named system commands.
for dir in "${HOME}/bin" "${HOME}/.local/bin" "${HOME}/go/bin" "${HOME}/.cargo/bin"; do
  [[ -d "${dir}" ]] && path=("${dir}" ${path})
done
unset dir

case "$OSTYPE" in
  linux*)

    # Use the systemd user ssh-agent (systemctl --user enable --now ssh-agent.socket).
    # Combined with `AddKeysToAgent yes` in ~/.ssh/config, keys load on first use.
    if [[ -n "${XDG_RUNTIME_DIR}" && -S "${XDG_RUNTIME_DIR}/ssh-agent.socket" ]]; then
      export SSH_AUTH_SOCK="${XDG_RUNTIME_DIR}/ssh-agent.socket"
    fi

    # Graphical passphrase prompt instead of a TTY prompt, when a display is present
    if [[ -n "${DISPLAY}${WAYLAND_DISPLAY}" && -x /usr/lib/gcr4-ssh-askpass ]]; then
      export SSH_ASKPASS=/usr/lib/gcr4-ssh-askpass
      export SSH_ASKPASS_REQUIRE=prefer
    fi

    # Point Docker-API clients (lazydocker, oxker, compose) at the rootless
    # Podman socket (systemctl --user enable --now podman.socket).
    if [[ -n "${XDG_RUNTIME_DIR}" && -S "${XDG_RUNTIME_DIR}/podman/podman.sock" ]]; then
      export DOCKER_HOST="unix://${XDG_RUNTIME_DIR}/podman/podman.sock"
    fi
    ;;

  darwin*)

    # Homebrew. Apple Silicon installs under /opt/homebrew, Intel under /usr/local.
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi

    # Command-line tools bundled with the macOS Emacs application.
    emacs_app_bin=/Applications/Emacs.app/Contents/MacOS/bin
    [[ -d "${emacs_app_bin}" ]] && path=("${emacs_app_bin}" ${path})
    unset emacs_app_bin

    # sdkman. Set SDKMAN_DIR only once we know the init script is really there,
    # so a missing formula does not leave a bogus path exported.
    if (( $+commands[brew] )); then
      sdkman_dir="$(brew --prefix sdkman-cli 2>/dev/null)/libexec"
      if [[ -s "${sdkman_dir}/bin/sdkman-init.sh" ]]; then
        export SDKMAN_DIR="${sdkman_dir}"
        source "${SDKMAN_DIR}/bin/sdkman-init.sh"
      fi
      unset sdkman_dir
    fi
    ;;
esac

# Put NVM's default Node version on PATH for login shells.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"

# Machine-specific login settings (e.g. workplace env vars). Not
# tracked in this repo. Sourced last so it can override anything set
# above.
[[ -f "${HOME}/.zprofile.local" ]] && source "${HOME}/.zprofile.local"
