# ==============================================================================
# НАСТРОЙКИ ZSH
# ==============================================================================

# 1. Добавляем пользовательскую папку ~/bin в PATH
export PATH="$HOME/bin:$PATH"

# 2. Настройка истории команд (нужно для подсказок и fzf)
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt SHARE_HISTORY          # Делиться историей между всеми открытыми терминалами
setopt HIST_IGNORE_DUPS       # Не сохранять одинаковые команды подряд
setopt HIST_IGNORE_ALL_DUPS   # Удалять более старые дубликаты
setopt HIST_FIND_NO_DUPS      # Не показывать дубли при поиске
setopt HIST_IGNORE_SPACE      # Не сохранять команды, начинающиеся с пробела

# 3. Включаем стандартную продвинутую систему автодополнения Zsh
autoload -Uz compinit
compinit -d "$HOME/.zcompdump"

# Автодополнение меню по Tab
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # регистронезависимый Tab

# 4. Инициализация умного промпта Starship (красивая строка приглашения)
if command -v starship &>/dev/null; then
    eval "$(starship init zsh)"
fi

# 5. Инициализация умного перемещения по папкам Zoxide (команда: z <часть_имени>)
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# 6. Интеграция нечеткого поиска FZF (Ctrl+R для истории, Ctrl+T для файлов)
if command -v fzf &>/dev/null; then
    eval "$(fzf --zsh)"
fi

# 7. Плагин zsh-autosuggestions (подсказки прошлых команд серым цветом)
if [ -f "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
    source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
    # Стиль подсказки: ненавязчивый серый цвет
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
    # Принятие подсказки по стрелке вправо или End
    bindkey '^[[C' forward-char
    bindkey '^[OF' end-of-line
fi

# 8. Плагин zsh-syntax-highlighting (подсветка синтаксиса команд в реальном времени)
# Важно: подключается самым последним из плагинов!
if [ -f "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
    source "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# ==============================================================================
# УДОБНЫЕ АЛИАСЫ
# ==============================================================================

# Подсветка и иконки для ls через eza
if command -v eza &>/dev/null; then
    alias ls='eza --group-directories-first --icons --color=auto'
    alias l='eza -lh --group-directories-first --icons --color=auto'
    alias ll='eza -la --group-directories-first --icons --git --color=auto'
    alias la='eza -a --group-directories-first --icons --color=auto'
    alias tree='eza --tree --icons'
else
    alias ls='ls --color=auto'
    alias ll='ls -la --color=auto'
fi

# Подсветка кода в файлах через bat и fzf в цветах Material You (ANSI)
if command -v bat &>/dev/null; then
    export BAT_THEME="ansi"
    alias cat='bat --paging=never'
    alias bcat='bat'
fi

if command -v fzf &>/dev/null; then
    export FZF_DEFAULT_OPTS="--height=60% --layout=reverse --border=rounded --margin=1 --padding=1 --color=bg+:-1,fg+:15,hl:4,hl+:12,info:6,prompt:4,pointer:5,marker:2,spinner:5,header:6,border:8"
    if command -v bat &>/dev/null; then
        export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :200 {} 2>/dev/null || ls -la {}'"
    fi
fi

# Kitty фишка: просмотр картинок в терминале
alias icat='kitty +kitten icat'

# ==============================================================================
# АВТОЗАПУСК FASTFETCH В KITTY
# ==============================================================================
if [[ -n "$KITTY_PID" || "$TERM" == "xterm-kitty" ]] && command -v fastfetch &>/dev/null; then
    fastfetch
fi
