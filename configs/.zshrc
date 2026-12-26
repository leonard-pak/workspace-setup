autoload -Uz add-zsh-hook

eza_chpwd() {
    eza -la --icons
}
add-zsh-hook chpwd eza_chpwd

if (( $+commands[thefuck] )); then
    eval "$(thefuck --alias f)"
fi

# Remove overstrikes before highlighting man pages.
export MANPAGER="sh -c 'col -bx | bat -p -lman'"
