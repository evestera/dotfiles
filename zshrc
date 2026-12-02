# Source Prezto.
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

unsetopt correct # don't try to autocorrect in shell
setopt append_create # if I try >>foo.txt and foo.txt does not exist, create it

export PATH="$HOME/.cargo/bin:$PATH"

if [[ -s "/usr/local/bin/brew" ]]; then
  eval $(/usr/local/bin/brew shellenv)
elif [[ -s "/opt/homebrew/bin/brew" ]]; then
  eval $(/opt/homebrew/bin/brew shellenv)
fi

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/dotfiles/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

export VISUAL=vim
export EDITOR=vim
export GUI_EDITOR=code

source "$HOME/dotfiles/zfunctions.zsh"

alias yse='ssh 95.215.45.137'

alias dotf="$GUI_EDITOR ~/dotfiles"
alias cdotf="cd ~/dotfiles"
alias cg="cd ~/gitproj"
alias cgr="cd $(git pwd)"
alias kladd="$GUI_EDITOR ~/kladd"
alias ckladd="cd ~/kladd"
alias mtg="~/gitproj/mtg/mtg"
alias ut="ut.ts"

alias jshell="jshell --startup DEFAULT --startup PRINTING --startup ~/dotfiles/startup.jsh"

if [[ `uname` == 'Darwin' ]]; then
  # MacOS-specific stuff
  alias power="system_profiler SPPowerDataType | extract-indented.ts 'AC Charger Information:'"
elif command -v wslinfo >/dev/null 2>&1; then
  # WSL stuff here
  alias open='explorer.exe'
  alias pbcopy='clip.exe'
  alias pbpaste='powershell.exe -Command Get-Clipboard'
  power() {
    powershell.exe -NoProfile -Command "Get-CimInstance -ClassName BatteryStatus -Namespace 'root\wmi'" | tr -d '\r'
  }
elif [[ `uname` == 'Linux' ]]; then
  alias open='xdg-open'
  alias pbcopy='xclip -selection clipboard'
  alias pbpaste='xclip -selection clipboard -o'
fi

if [[ -x "$(command -v fzf)" && -o interactive && -t 0 ]]; then
  source <(fzf --zsh)
fi

if [[ -s "$HOME/dotfiles/zshrc.local" ]]; then
  source "$HOME/dotfiles/zshrc.local"
fi

if [[ -s "$HOME/.deno/env" ]]; then
  source "$HOME/.deno/env"
fi

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
