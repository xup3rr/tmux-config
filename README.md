# tmux-config

A customized tmux configuration with i3wm-like keybindings, vim-style copy mode, and a feature-rich status bar.

![tmux](https://img.shields.io/badge/tmux-3.0+-green?logo=tmux)
![License](https://img.shields.io/badge/license-MIT-blue)

## Features

- **i3wm-like workflow** — `Alt+number` to switch workspaces, `Alt+hjkl` for pane navigation (via [tmux-tilish](https://github.com/jabirali/tmux-tilish))
- **Vim-style copy mode** — familiar vim keybindings for selection and copying
- **Rich status bar** — CPU, RAM, battery, network bandwidth, and online status
- **Golden ratio pane resizing** — active pane auto-resizes for comfortable editing (`Alt+g` to toggle)
- **Nested session support** — `F12` toggles keybindings for working with remote tmux sessions
- **Mouse support** — enabled for pane selection and scrolling
- **256-color & RGB support** — proper terminal colors with RGB override

## Quick Install

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/xup3rr/tmux-config/main/install.sh)
```

Or with `wget`:

```bash
bash <(wget -qO- https://raw.githubusercontent.com/xup3rr/tmux-config/main/install.sh)
```

### Manual Install

```bash
git clone https://github.com/xup3rr/tmux-config.git ~/.tmux
echo 'source-file ~/.tmux/tmux.conf' > ~/.tmux.conf
chmod +x ~/.tmux/yank.sh ~/.tmux/renew_env.sh

# Install TPM and plugins
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
~/.tmux/plugins/tpm/bin/install_plugins
```

### Dependencies

**Required:**

```bash
# macOS
brew install tmux git

# Ubuntu/Debian
sudo apt install tmux git

# Arch
sudo pacman -S tmux git
```

**Optional** (for full status bar support):

```bash
# macOS
brew install gawk coreutils

# Ubuntu/Debian
sudo apt install gawk net-tools coreutils xsel

# Arch
sudo pacman -S gawk net-tools coreutils xsel

# Fedora
sudo dnf install gawk net-tools coreutils xsel
```

> **Note:**
>
> - **`gawk`** — GNU awk (Ubuntu ships `mawk` by default, which is not fully compatible with the sysstat and network bandwidth plugins)
> - **`net-tools`** — provides `netstat`, required by the [tmux-network-bandwidth](https://github.com/xamut/tmux-network-bandwidth) plugin
> - **`coreutils`** — provides `numfmt`, required by the network bandwidth plugin (likely already installed)
> - **`xsel`** (or `xclip`) — clipboard integration for copy mode (`y`, `Enter`, etc.). Without either, the config falls back to OSC 52 escape sequences (supported by most modern terminals). On macOS, `pbcopy` is used automatically.

## Auto-start tmux on login

Add the following snippet to your `~/.bashrc` or `~/.zshrc` to automatically attach to an existing tmux session (or create a new one) when you open a terminal:

```bash
# Auto-start tmux
if command -v tmux &> /dev/null && [ -z "$TMUX" ]; then
    tmux attach -t 0 || tmux new -s 0
fi
```

> **Tip:** If you prefer to only auto-start tmux on **remote/SSH sessions**, wrap it with an SSH check:
>
> ```bash
> if command -v tmux &> /dev/null && [ -z "$TMUX" ] && [ -n "$SSH_CONNECTION" ]; then
>     tmux attach -t 0 || tmux new -s 0
> fi
> ```

## Uninstall

Run the bundled uninstaller:

```bash
~/.tmux/uninstall.sh
```

Or remove manually:

```bash
rm -rf ~/.tmux ~/.tmux.conf
```

## Plugins

This configuration uses [TPM (Tmux Plugin Manager)](https://github.com/tmux-plugins/tpm) to manage the following plugins:

| Plugin                                                                         | Description                                              |
| ------------------------------------------------------------------------------ | -------------------------------------------------------- |
| [tpm](https://github.com/tmux-plugins/tpm)                                     | Tmux Plugin Manager                                      |
| [tmux-battery](https://github.com/tmux-plugins/tmux-battery)                   | Battery percentage and icon in status bar                |
| [tmux-prefix-highlight](https://github.com/tmux-plugins/tmux-prefix-highlight) | Highlights when prefix key is pressed                    |
| [tmux-online-status](https://github.com/tmux-plugins/tmux-online-status)       | Online/offline indicator in status bar                   |
| [tmux-copycat](https://github.com/tmux-plugins/tmux-copycat)                   | Enhanced search in copy mode                             |
| [tmux-open](https://github.com/tmux-plugins/tmux-open)                         | Open highlighted selection with system default app       |
| [tmux-plugin-sysstat](https://github.com/xup3rr/tmux-plugin-sysstat)           | CPU and RAM usage in status bar (forked with locale fix) |
| [tmux-network-bandwidth](https://github.com/xamut/tmux-network-bandwidth)      | Network upload/download speed in status bar              |
| [tmux-tilish](https://github.com/jabirali/tmux-tilish)                         | i3wm-like keybindings for tmux                           |

---

## Keybindings

Prefix key: **`Ctrl+a`**

### General (Prefix + key)

| Keybinding | Description                              |
| ---------- | ---------------------------------------- |
| `a`        | Send prefix to nested session            |
| `C-e`      | Edit `tmux.conf` in `$EDITOR` and reload |
| `C-r`      | Reload tmux config                       |
| `c`        | New window (keep current path)           |
| `r`        | Rename window                            |
| `R`        | Rename session                           |
| `\|`       | Split pane horizontally                  |
| `_`        | Split pane vertically                    |
| `C-[`      | Previous window (repeatable)             |
| `C-]`      | Next window (repeatable)                 |
| `[`        | Select previous pane (repeatable)        |
| `]`        | Select next pane (repeatable)            |
| `Tab`      | Last window (MRU)                        |
| `C-o`      | Swap pane down                           |
| `+`        | Zoom pane                                |
| `L`        | Link window from another session         |
| `\`        | Swap with first pane                     |
| `x`        | Kill pane                                |
| `X`        | Kill window                              |
| `C-x`      | Kill other windows (confirm)             |
| `Q`        | Kill session (confirm)                   |
| `C-u`      | Merge session with another               |
| `d`        | Detach                                   |
| `D`        | Detach other clients                     |
| `C-s`      | Toggle status bar                        |
| `m`        | Toggle monitor activity                  |
| `M`        | Set monitor silence interval             |
| `p`        | Paste buffer                             |
| `C-p`      | Choose buffer                            |
| `$`        | Renew environment                        |

### Copy Mode (vi-style)

| Keybinding          | Description                 |
| ------------------- | --------------------------- |
| `Enter`             | Copy and cancel             |
| `y`                 | Copy and cancel             |
| `Y`                 | Copy line                   |
| `D`                 | Copy to end of line         |
| `C-j`               | Copy and cancel             |
| `A`                 | Append selection and cancel |
| `PageUp / PageDown` | Page up/down                |

### No-Prefix Bindings

| Keybinding        | Description                                      |
| ----------------- | ------------------------------------------------ |
| `Alt + Up`        | Enter copy mode                                  |
| `Alt + w`         | Kill pane                                        |
| `Alt + g`         | Toggle golden ratio resize on/off                |
| `Alt + Shift + g` | Set golden ratio percentage                      |
| `F12`             | Toggle key bindings off/on (for nested sessions) |

### Alt+key Bindings (tmux-tilish)

| Keybinding              | Description                  |
| ----------------------- | ---------------------------- |
| `Alt + 0-9`             | Switch to workspace 0-9      |
| `Alt + Shift + 0-9`     | Move pane to workspace 0-9   |
| `Alt + h`               | Focus pane left              |
| `Alt + j`               | Focus pane down              |
| `Alt + k`               | Focus pane up                |
| `Alt + l`               | Focus pane right             |
| `Alt + Shift + h/j/k/l` | Move pane left/down/up/right |
| `Alt + o`               | Cycle focus                  |
| `Alt + Shift + o`       | Cycle pane position          |
| `Alt + Enter`           | Create new pane              |
| `Alt + s`               | Layout: split then vsplit    |
| `Alt + Shift + s`       | Layout: only split           |
| `Alt + v`               | Layout: vsplit then split    |
| `Alt + Shift + v`       | Layout: only vsplit          |
| `Alt + t`               | Layout: fully tiled          |
| `Alt + z`               | Zoom (fullscreen)            |
| `Alt + r`               | Refresh layout               |
| `Alt + n`               | Name workspace               |
| `Alt + Shift + q`       | Close pane                   |
| `Alt + Shift + e`       | Detach tmux                  |
| `Alt + Shift + c`       | Reload config                |

### TPM Plugin Manager

| Keybinding        | Description               |
| ----------------- | ------------------------- |
| `Ctrl+a, Shift+I` | Install plugins           |
| `Ctrl+a, Shift+U` | Update plugins            |
| `Ctrl+a, Alt+u`   | Uninstall removed plugins |

## File Structure

```
~/.tmux/
├── tmux.conf           # Main configuration
├── tmux.remote.conf    # Overrides for remote/nested sessions
├── yank.sh             # Clipboard integration (pbcopy, xsel, xclip, OSC 52)
├── renew_env.sh        # Refresh environment variables in running panes
├── install.sh          # Installation script
├── uninstall.sh        # Uninstallation script
└── plugins/            # TPM-managed plugins (auto-installed)
    └── tpm/
```

## Nested Sessions (Local + Remote)

When you SSH into a remote machine that also runs this tmux config, press **`F12`** to disable local keybindings. All keystrokes will then pass through to the remote tmux session. Press **`F12`** again to re-enable local bindings.

Visual cues:

- Status bar changes to a muted color scheme when keys are **OFF**
- An **`OFF`** badge appears in the status bar

## Credits

This configuration is based on [gpakosz/.tmux](https://github.com/gpakosz/.tmux) ("Oh my tmux!") by [Gregory Pakosz](https://github.com/gpakosz), with customizations including:

- [tmux-tilish](https://github.com/jabirali/tmux-tilish) i3wm-like keybindings
- Golden ratio automatic pane resizing
- Custom color theme and status bar layout
- Additional plugin integrations ([sysstat](https://github.com/xup3rr/tmux-plugin-sysstat), [network-bandwidth](https://github.com/xamut/tmux-network-bandwidth))

## License

MIT
