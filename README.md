# Dotfiles: Lniri + Noctalia Shell (Material You)

Персональная конфигурация рабочего окружения на Artix Linux (Wayland):
- **Композитор:** `lniri` / `niri` (скролл-тайлинг, `liquid-glass`, блюр, скругления, тени)
- **Оболочка:** `noctalia` (Material You `m3-tonal-spot`, бар, док, виджеты, экран блокировки)
- **Терминал и CLI:** `kitty`, `zsh`, `starship`, `fastfetch`, `btop`, `fzf` + `bat`
- **Скрипты:** визуальная галерея обоев (`Mod+W`), тогл Mullvad VPN (`Mod+M`)
- **Загрузка и вход:** кастомная тема Plymouth `noctalia` для LUKS + `lightdm-gtk-greeter`

## Быстрый старт

```bash
git clone https://github.com/nindaty3/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Установщик интерактивно предложит выбрать нужные пакеты из `packages/` и применит конфиги (с автоматическим созданием резервных копий `.bak`).
