# nabz-rice (generated: edit quickshell/rice/nabz.zsh)
# source this from ~/.zshrc

# history: shared between terminals, no duplicates
HISTFILE=~/.zsh_history HISTSIZE=50000 SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks
setopt interactive_comments auto_cd

# tab completion with an arrow-key menu, case-insensitive
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors 'di=34' 'ln=36' 'ex=32'

# keys: up/down search history by what's already typed
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# traditional prompt: [user@host dir]$  (red $ after a failed command)
PROMPT='%F{#@muted@}[%f%F{#@accent@}%n@%m%f %F{#@cream@}%1~%f%F{#@muted@}]%f%(?..%F{#d9705f})%(!.#.$)%f '

alias ls='ls --color=auto' grep='grep --color=auto' ll='ls -lah'

# helpers, each skipped if not installed
(( $+commands[fzf] )) && source <(fzf --zsh)   # Ctrl+R history, Ctrl+T files
p=/usr/share/zsh/plugins
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#@muted@'
[[ -r $p/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source $p/zsh-autosuggestions/zsh-autosuggestions.zsh
# syntax highlighting has to be loaded last
[[ -r $p/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && source $p/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
true
