# Environment
set -gx EDITOR nvim
set -gx NIX_DAEMON_SOCKET_PATH /var/nix/daemon-socket/socket
set -gx JAVA_HOME /opt/java/jdk-25.0.5.1+2

# User executables
fish_add_path --path --move ~/.local/bin ~/.bun/bin ~/go/bin "$JAVA_HOME/bin"

if status is-interactive
    # Disable the startup greeting
    set -g fish_greeting

    zoxide init fish | source

    starship init fish | source

    fzf --fish | source

    alias cd='z'

    probe-rs complete install
end
