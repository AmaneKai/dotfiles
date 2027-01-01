zshrc_path="${(%):-%x}"
DOTFILES="${zshrc_path:A:h:h}"
[[ -d "$DOTFILES/bin" ]] || DOTFILES="$HOME/Dotfiles"
unset zshrc_path
export DOTFILES

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
else
    autoload -Uz compinit && compinit
fi

export EDITOR="nvim"
export VISUAL="nvim"
export BUN_INSTALL="$HOME/.bun"

typeset -U path
path=(
    "$DOTFILES/bin"
    "$HOME/.local/bin"
    "$HOME/Library/Python/3.14/bin"
    "$HOME/.local/share/nvim/mason/bin"
    "$HOME/.npm-global/bin"
    "$BUN_INSTALL/bin"
    "/opt/homebrew/opt/openjdk/bin"
    $path
)

[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
[[ -f "$HOME/.config/laravel-cli/env.sh" ]] && source "$HOME/.config/laravel-cli/env.sh"
command -v go &>/dev/null && path+=("$(go env GOPATH)/bin")
command -v zoxide &>/dev/null && eval "$(zoxide init zsh)"
[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"

bindkey -s '^f' 'tmux-sessionizer\n'

alias vi="nvim"
alias ctags="/opt/homebrew/bin/ctags"

_eza="eza --icons=auto"
alias ls="$_eza"
alias ll="$_eza -lg"
alias la="$_eza -lag"
alias l="$_eza --tree --git-ignore --level=5 --group-directories-first"

alias ytdl-mp4="yt-dlp -f 'bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best'"

alias g='git'
compdef g=git
# Homebrew's _git delegates to git-completion.bash, which looks up _git_<cmd>
# (run under ksh emulation) instead of zsh's _git-<cmd>.
_git_purge() {
    case "$cword" in
    2) __gitcomp_nl "$(git for-each-ref --format='%(refname:short)' refs/heads 2>/dev/null)" ;;
    3) __gitcomp_nl "$(git remote 2>/dev/null)" ;;
    esac
}

# Homebrew's emacs is terminal-only; use the GUI build like on Linux (-nw still works)
unalias emacs 2>/dev/null
emacs() { /Applications/Emacs.app/Contents/MacOS/Emacs "$@" }

# Sorts ~/Downloads and ~/Pictures and deletes .DS_Store files, at most once a day
command -v tidy &>/dev/null && tidy &!
