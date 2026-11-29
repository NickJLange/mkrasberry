# Aliases and tab completion for /usr/sbin/sub and /usr/sbin/userctl.
# Installed as /etc/profile.d/userctl.sh; copy into ~/.bashrc for one user.

# /etc/profile sources profile.d for every POSIX login shell (sh, dash, ...),
# and everything below is bash-only.
[ -n "${BASH_VERSION:-}" ] || return 0

# The trailing space makes bash expand an alias in the next word too, so
# per-user shortcuts work after userctl or sub, for example:
#   alias app='appuser'    then    userctl app status
alias userctl='/usr/sbin/userctl '
alias sub='/usr/sbin/sub '

# Example per-user shortcut:
# alias appctl='userctl appuser'

# First word: a username. After that: complete as "systemctl --user ...".
_userctl_complete() {
    if [[ $COMP_CWORD -eq 1 ]]; then
        mapfile -t COMPREPLY < <(compgen -u -- "${COMP_WORDS[1]}")
        return 0
    fi

    # Load systemd's completion on first use, through bash-completion's
    # loader when it is present.
    if ! declare -F _systemctl >/dev/null; then
        if declare -F _completion_loader >/dev/null; then
            _completion_loader systemctl
        elif [[ -r /usr/share/bash-completion/completions/systemctl ]]; then
            # shellcheck source=/dev/null
            source /usr/share/bash-completion/completions/systemctl
        fi
        declare -F _systemctl >/dev/null || return 0
    fi

    # Rewrite "userctl <user> args..." as "systemctl --user args...". The new
    # command line has as many words as the old one, so COMP_CWORD stays the
    # same; COMP_LINE and COMP_POINT move by the change in length, because
    # bash-completion reads them to find the word under the cursor.
    local rest="${COMP_LINE#*"${COMP_WORDS[0]}"}"
    rest="${rest#*"${COMP_WORDS[1]}"}"
    local line="systemctl --user${rest}"
    COMP_POINT=$((COMP_POINT + ${#line} - ${#COMP_LINE}))
    COMP_LINE="$line"
    COMP_WORDS=(systemctl --user "${COMP_WORDS[@]:2}")
    _systemctl
}
complete -F _userctl_complete userctl
