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
command -v go &>/dev/null && path+=("$(go env GOPATH)/bin")
command -v zoxide &>/dev/null && eval "$(zoxide init zsh)"
[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"

bindkey -s '^f' 'tmux-sessionizer\n'

alias vi="nvim"
alias ctags="/opt/homebrew/bin/ctags"

_eza="eza --icons=auto"
_eza_bare="$_eza --tree --no-permissions --no-user --no-time --no-filesize"
alias ls="$_eza"
alias ll="$_eza -lg"
alias la="$_eza -lag"
alias lt="$_eza -lag"
alias lt1="$_eza -lag --level=1"
alias lt2="$_eza -lag --level=2"
alias lt3="$_eza -lag --level=3"
alias l="$_eza --tree --git-ignore --level=5 --group-directories-first"
alias lw="$_eza_bare --git-ignore --level=5"
alias l1="$_eza_bare --level=3"
alias l2="$_eza_bare --level=4"

alias grun="./gradlew run -q --console=plain"
alias report="open build/reports/tests/test/index.html"
alias jqinit='npm init -y && npm install --save-dev @types/jquery'

alias ytdl-mp3="yt-dlp -x --audio-format mp3 --audio-quality 0"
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

alias schd='open "$HOME/College/Schedule/Y2T3/image.png"'

# Homebrew's emacs is terminal-only; use the GUI build like on Linux (-nw still works)
unalias emacs 2>/dev/null
emacs() { /Applications/Emacs.app/Contents/MacOS/Emacs "$@" }

# Runs a notebook in place, then exports it as a PDF
nb-export() {
    local notebook="${1:?usage: nb-export <file.ipynb>}"
    .venv/bin/python -m nbconvert --to notebook --execute "$notebook" --output "$notebook" \
        && .venv/bin/jupyter nbconvert --to webpdf "$notebook"
}

jupy() { jupytext "${1:?usage: jupy <file.py>}" --to notebook }

ginit() {
    local project_name="${1:?usage: ginit <project-name>}"
    gradle init --type java-application --package "$project_name"
}

nbkernel() {
    local name="${1:-${PWD:t}}"
    if [[ ! -x .venv/bin/python ]]; then
        echo "nbkernel: no .venv here, run nbinit first" >&2
        return 1
    fi
    uv pip install ipykernel || return
    .venv/bin/python -m ipykernel install --user --name "$name" --display-name "$name" || return
    echo "✓ kernel '$name' ready — :NotebookSetKernel $name"
}

nbinit() {
    local name="${1:-${PWD:t}}"
    uv venv .venv || return
    if [[ -f requirements.txt ]]; then
        uv pip install -r requirements.txt || return
    fi
    nbkernel "$name"
}

# Sorts ~/Downloads and ~/Pictures and deletes .DS_Store files, at most once a day
command -v tidy &>/dev/null && tidy &!
