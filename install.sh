#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info()  { printf "\033[1;34m==>\033[0m %s\n" "$*"; }
ok()    { printf "\033[1;32m✓\033[0m %s\n" "$*"; }
warn()  { printf "\033[1;33m!\033[0m %s\n" "$*"; }

read_pkg_list() {
    grep -vE '^\s*(#|$)' "$1"
}

select_packages_fzf() {
    local title="$1"
    shift
    printf '%s\n' "$@" | fzf --multi \
        --prompt="$title > " \
        --header="Tab: выбрать/снять | Ctrl+A: выбрать все | Enter: подтвердить" \
        --bind="ctrl-a:select-all" \
        --height=70% --layout=reverse --border=rounded || true
}

select_packages_fallback() {
    local title="$1"
    shift
    local pkgs=("$@")
    echo ""
    info "$title (введите номера через пробел, 'all' для всех или Enter чтобы пропустить):"
    local i=1
    for p in "${pkgs[@]}"; do
        printf "  %2d) %s\n" "$i" "$p"
        ((i++))
    done
    read -r -p "> " reply
    if [[ "$reply" == "all" ]]; then
        printf '%s\n' "${pkgs[@]}"
        return
    fi
    for idx in $reply; do
        if [[ "$idx" =~ ^[0-9]+$ ]] && (( idx >= 1 && idx <= ${#pkgs[@]} )); then
            echo "${pkgs[$((idx-1))]}"
        fi
    done
}

choose_packages() {
    local title="$1"
    local file="$2"
    mapfile -t all_pkgs < <(read_pkg_list "$file")
    if (( ${#all_pkgs[@]} == 0 )); then
        return
    fi
    if command -v fzf &>/dev/null; then
        select_packages_fzf "$title" "${all_pkgs[@]}"
    else
        select_packages_fallback "$title" "${all_pkgs[@]}"
    fi
}

install_packages() {
    info "Выбор пакетов для установки"

    mapfile -t core_sel < <(choose_packages "Базовые пакеты (core)" "$DOTFILES_DIR/packages/core.txt")
    mapfile -t apps_sel < <(choose_packages "Приложения (apps)" "$DOTFILES_DIR/packages/apps.txt")

    local repo_pkgs=("${core_sel[@]}" "${apps_sel[@]}")
    if (( ${#repo_pkgs[@]} > 0 )); then
        info "Устанавливаю пакеты из официальных репозиториев: ${repo_pkgs[*]}"
        sudo pacman -S --needed "${repo_pkgs[@]}"
        ok "Пакеты из репозиториев установлены"
    else
        warn "Пакеты из официальных репозиториев пропущены"
    fi

    mapfile -t aur_sel < <(choose_packages "Пакеты AUR" "$DOTFILES_DIR/packages/aur.txt")
    if (( ${#aur_sel[@]} > 0 )); then
        if command -v yay &>/dev/null; then
            info "Устанавливаю AUR-пакеты: ${aur_sel[*]}"
            yay -S --needed "${aur_sel[@]}"
            ok "AUR-пакеты установлены"
        else
            warn "yay не найден. Установите yay и выполните: yay -S --needed ${aur_sel[*]}"
        fi
    fi
}

backup_and_copy() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        cp -a "$dst" "${dst}.bak.$(date +%Y%m%d%H%M%S)"
    fi
    cp -a "$src" "$dst"
}

install_dotfiles() {
    info "Устанавливаю dotfiles в ~/.config, ~/bin и ~/"

    backup_and_copy "$DOTFILES_DIR/config/lniri/config.kdl" "$HOME/.config/lniri/config.kdl"
    backup_and_copy "$DOTFILES_DIR/config/niri/noctalia.kdl" "$HOME/.config/niri/noctalia.kdl"
    backup_and_copy "$DOTFILES_DIR/config/noctalia/settings.toml" "$HOME/.local/state/noctalia/settings.toml"

    backup_and_copy "$DOTFILES_DIR/config/kitty/kitty.conf" "$HOME/.config/kitty/kitty.conf"
    backup_and_copy "$DOTFILES_DIR/config/kitty/theme.conf" "$HOME/.config/kitty/theme.conf"
    backup_and_copy "$DOTFILES_DIR/config/kitty/themes/noctalia.conf" "$HOME/.config/kitty/themes/noctalia.conf"

    backup_and_copy "$DOTFILES_DIR/config/btop/btop.conf" "$HOME/.config/btop/btop.conf"
    backup_and_copy "$DOTFILES_DIR/config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    backup_and_copy "$DOTFILES_DIR/config/starship.toml" "$HOME/.config/starship.toml"

    for f in settings.ini gtk.css noctalia.css; do
        backup_and_copy "$DOTFILES_DIR/config/gtk-3.0/$f" "$HOME/.config/gtk-3.0/$f"
        backup_and_copy "$DOTFILES_DIR/config/gtk-4.0/$f" "$HOME/.config/gtk-4.0/$f"
    done

    mkdir -p "$HOME/bin"
    cp -a "$DOTFILES_DIR/bin/"* "$HOME/bin/"
    chmod +x "$HOME/bin/wallpaper-gallery.sh" "$HOME/bin/mullvad-toggle.sh"

    backup_and_copy "$DOTFILES_DIR/home/.zshrc" "$HOME/.zshrc"

    ok "Dotfiles установлены"
}

install_system_themes() {
    read -r -p "Установить тему Plymouth (noctalia) и конфиг LightDM? [y/N]: " ans
    if [[ ! "$ans" =~ ^[YyДд]$ ]]; then
        return
    fi

    info "Устанавливаю тему Plymouth noctalia и LightDM"
    sudo mkdir -p /usr/share/plymouth/themes/noctalia
    sudo install -m 644 "$DOTFILES_DIR/system/plymouth-noctalia/"* /usr/share/plymouth/themes/noctalia/
    sudo install -m 644 "$DOTFILES_DIR/system/lightdm-gtk-greeter.conf" /etc/lightdm/lightdm-gtk-greeter.conf

    if command -v plymouth-set-default-theme &>/dev/null; then
        sudo plymouth-set-default-theme -R noctalia
    fi
    ok "Системные темы установлены"
}

main() {
    info "Установщик Lniri + Noctalia Material You Dotfiles"
    read -r -p "1) Выбрать и установить программы? [Y/n]: " do_pkgs
    if [[ ! "$do_pkgs" =~ ^[NnНн]$ ]]; then
        install_packages
    fi

    read -r -p "2) Скопировать dotfiles? [Y/n]: " do_dots
    if [[ ! "$do_dots" =~ ^[NnНн]$ ]]; then
        install_dotfiles
    fi

    install_system_themes
    ok "Готово!"
}

main "$@"
