#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
clear

_minimal() {

    local packages=(
      bash-completion
      eza
      fd
      fish
      git
      gzip
      less
      mandoc
      termux-services
      unzip
      uv
      wget
      which
      xz-utils
    )

    pkg install -y "${packages[@]}"

}

_base() {

    local packages=(
      android-tools
      bat
      bison
      clang
      cpio
      deno
      ffmpeg
      lz4
      make
      mandoc
      ncurses
      perl
      pkg-config
      python
      shc
      termux-tools
      yt-dlp
    )

    pkg install -y "${packages[@]}"

}


# mirrors
cat <<EOF > $PREFIX/etc/apt/sources.list
deb https://packages.termux.dev/apt/termux-main stable main
deb https://grimler.se/termux/termux-main stable main
EOF

echo; apt update -y
echo; apt install -y ca-certificates
echo; apt upgrade -y; echo
_minimal

echo; echo "Base setup completed."; echo

# sv-enable sshd
# sv-enable ssh-agent

_base

root_packages=(
tsu
blk-utils
mount-utils
btop
ethtool
hping3
macchanger
wireless-tools
)


if su -c 'id' >/dev/null 2>&1; then

    echo; echo "Root access granted. Installing root packages."; echo

    # root repo
    mkdir -p "$PREFIX/etc/apt/sources.list.d"

    # https://raw.githubusercontent.com/termux/termux-packages/refs/heads/master/packages/root-repo/build.sh
    cat <<'EOF' > "$PREFIX/etc/apt/sources.list.d/root.list"
# The root termux repository, with cloudflare cache
deb https://packages-cf.termux.dev/apt/termux-root/ root stable
# The root termux repository, without cloudflare cache
# deb https://packages.termux.dev/apt/termux-root/ root stable
EOF

    pkg install -y termux-keyring; echo
    pkg update -y; echo;
    pkg install -y "${root_packages[@]}"

    if su -c 'command -v bash' >/dev/null 2>&1; then

        cat <<EOF > "$HOME/.profile"
printf "\033c"

su -c 'bash'
# exec su -c 'bash'
EOF

    fi

else

    echo; echo "No root access. Skipping root packages."; echo

fi

pkg autoclean 1>/dev/null
pkg clean

mkdir -p "$HOME/.termux"
cat <<EOF > "$HOME/.termux/termux.properties"
allow-external-apps = true
disable-terminal-session-change-toast = true
terminal-transcript-rows = 3000
terminal-cursor-blink-rate = 700
EOF

echo "" > "$PREFIX/etc/motd"

# minimal fish config
mkdir -p "$HOME/.config/fish"
cat <<EOF > "$HOME/.config/fish/config.fish"
set -g fish_greeting ""

alias cls='printf "\033c"; echo'

alias ll='ls -lhog'
alias lll='ls -lAhog'

alias ..='cd ..'
EOF

echo
if chsh -s "fish"; then
    exit 0
fi

echo "y" | termux-setup-storage 1>/dev/null
