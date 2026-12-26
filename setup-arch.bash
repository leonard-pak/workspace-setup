#!/bin/bash
set -eo pipefail

SCRIPT_PATH=$(readlink -f "$0")
SCRIPT_DIR=$(dirname "$SCRIPT_PATH")

i_pkg() {
    local pkg=$1
    if ! pacman -Qi "$pkg" > /dev/null 2>&1; then
        echo "Пакет $pkg не найден. Установка..."
        sudo pacman -Sy --noconfirm "$pkg"
    else
        echo "Пакет $pkg уже установлен."
    fi
}

append_once() {
    local file=$1 line=$2
    if [[ ! -f $file ]] || ! grep -Fxq -- "$line" "$file"; then
        printf '\n%s\n' "$line" >> "$file"
    fi
}

link_config() {
    local source=$1 target=$2
    if [[ -L $target && $source -ef $target ]]; then
        return
    fi
    ln -sT "$source" "$target"
}

# Prepare
i_pkg wget
i_pkg curl
i_pkg git

# Install zsh and oh-my-zsh
i_pkg zsh
if [[ ! -d "$HOME"/.oh-my-zsh ]]; then
    installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
    RUNZSH=no sh -c "$installer"
elif [[ ! -f "$HOME"/.zshrc ]]; then
    cp "$HOME"/.oh-my-zsh/templates/zshrc.zsh-template "$HOME"/.zshrc
fi

# Change zsh theme
sed -i --follow-symlinks 's/^ZSH_THEME=.*/ZSH_THEME="gozilla"/' "$HOME"/.zshrc

# Install Hack Nerd Font
i_pkg fontconfig
sudo mkdir -p /usr/local/share/fonts/hack
wget -O - https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.tar.xz | sudo tar Jx -C /usr/local/share/fonts/hack
sudo chown -R root: /usr/local/share/fonts/hack
sudo find /usr/local/share/fonts/hack -type f -exec chmod 644 {} +
sudo fc-cache -v

# Install EZA
i_pkg eza

# Install thefuck
i_pkg thefuck

# Install vim
i_pkg vim
if ! grep -Fxq "source $SCRIPT_DIR/configs/.vimrc" /etc/vimrc 2>/dev/null; then
    append_once "$HOME"/.vimrc "source ${SCRIPT_DIR// /\\ }/configs/.vimrc"
fi
git config --global core.editor "vim"

# Install bat
i_pkg bat
i_pkg util-linux

# Upgrade .zshrc
for config in .zshrc shell/aliases shell/aliases-arch; do
    append_once "$HOME"/.zshrc "$(printf 'source %q' "$SCRIPT_DIR/configs/$config")"
done

# Install tmux
i_pkg tmux
i_pkg wl-clipboard
link_config "$SCRIPT_DIR"/configs/.tmux.conf "$HOME"/.tmux.conf

# Install alacritty
i_pkg alacritty
mkdir -p "$HOME"/.config/alacritty/
link_config "$SCRIPT_DIR"/configs/alacritty.toml "$HOME"/.config/alacritty/alacritty.toml

# Add zsh plugins
i_pkg zsh-syntax-highlighting
append_once "$HOME"/.zshrc "source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
sed -i --follow-symlinks "s/^plugins=(.*)$/plugins=(git sudo history)/" "$HOME"/.zshrc

# Others
i_pkg flameshot
mkdir -p "$HOME"/run-or-raise/
link_config "$SCRIPT_DIR"/configs/shortcuts.conf "$HOME"/run-or-raise/shortcuts.conf
