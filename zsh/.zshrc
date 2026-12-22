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
# Plasma sets its own Qt platform theme; use plasma-integration (kde) on other desktops (i3)
[[ "$XDG_CURRENT_DESKTOP" != *KDE* ]] && export QT_QPA_PLATFORMTHEME="kde"

export MESA_GL_VERSION_OVERRIDE=4.5
export MESA_GLSL_VERSION_OVERRIDE=450
export vblank_mode=0

export BUN_INSTALL="$HOME/.bun"

# (N-/) keeps only the folders that exist, so missing toolchains leave no dead entries.
typeset -U path
path=(
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"(N-/)
    "$DOTFILES/bin"
    "$HOME/.npm-global/bin"(N-/)
    "$BUN_INSTALL/bin"(N-/)
    "$HOME/.ghcup/bin"(N-/)
    "$HOME/.deno/bin"(N-/)
    $path
)

for env_file in "$HOME/.cargo/env" "$HOME/.ghcup/env" "$HOME/.deno/env" "$BUN_INSTALL/_bun"; do
    [[ -s "$env_file" ]] && source "$env_file"
done
unset env_file

command -v go &>/dev/null && path+=("$(go env GOPATH)/bin")
command -v zoxide &>/dev/null && eval "$(zoxide init zsh)"
command -v java &>/dev/null && export JAVA_HOME="${$(readlink -f "$(command -v java)"):h:h}"

bindkey -s '^f' 'tmux-sessionizer\n'

alias vi="nvim"
# -a '' starts the Emacs daemon on first use
alias em="emacsclient -nw -a ''"
alias emg="emacsclient -c -n -a ''"

_eza="eza --icons=auto"
alias ls="$_eza"
alias ll="$_eza -lg"
alias la="$_eza -lag"
alias l="$_eza --tree --git-ignore --level=3 --group-directories-first"
unset _eza

alias grun="./gradlew run -q --console=plain"
alias jqinit='npm init -y && npm install --save-dev @types/jquery'
alias preflight="bunx prisma generate && bun run check && bun run test && bun run build"

alias ytdl-mp3="yt-dlp -x --audio-format mp3 --audio-quality 0"
alias ytdl-mp4="yt-dlp -f 'bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best'"

alias g='git'
compdef g=git

zstyle ':completion:*:*:git:*' user-commands purge:'delete a branch locally and on its remote'
_git-purge() {
    _arguments '1:branch:__git_branch_names' '2:remote:__git_remotes'
}

ginit() {
    local project_name="${1:?usage: ginit <project-name>}"
    gradle init --type java-application --package "$project_name"
}

command -v organize-downloads &>/dev/null && organize-downloads --quiet
