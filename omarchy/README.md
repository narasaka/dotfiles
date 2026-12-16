# Omarchy

This profile was captured on Omarchy 4.6.0. Run the commands from the repo root.
The ordinary Mac and Ubuntu installations skip these files.

## Restore the desktop

Install GNU Stow, Ghostty and `ttf-bitstream-vera-mono-nerd`. Set up Hex and
its speech model first if you use dictation. Install Ardia, Claude and Tailscale
before applying preferences if you want those integrations.

```sh
./install.sh
./install.sh --omarchy
./omarchy/preferences.sh
```

The first command links shared files such as Zsh, Git, tmux, Neovim and
OpenCode. The second links only the files under `omarchy/desktop`. The
installer asks about existing files. Press `d` to compare, Space to select a
replacement and Enter to confirm. It preselects identical files and moves
replaced files into `~/.dotfiles-backup/` under a timestamp.

Run the last command in a running Omarchy session. It applies preferences
through the desktop tools and can restart the shell, reload apps or prompt
for locale setup. It will replace your selected theme, wallpaper, city list
and defaults. To keep your current choices, skip it. Log back in for all
changes to take effect.

| Where to edit | What it controls |
| --- | --- |
| [bindings.lua](desktop/.config/hypr/bindings.lua) | Super + H/J/K/L focus, swap and monitor movement, Super + Shift + F maximize, hold Right Ctrl to dictate |
| [input.lua](desktop/.config/hypr/input.lua) | Caps Lock as Escape and click to focus |
| [hex.config.ts](desktop/.config/hex/hex.config.ts) | Trim and lowercase transformations. The global mode uses lowercase except acronyms. |
| [mise](desktop/.config/mise/config.toml) | Go and the Neovim language tools. Run `mise install` to fetch them. |
| [Discord](desktop/.local/share/applications/Discord.desktop) | Open or focus the web app |
| [preferences.sh](preferences.sh) | Last Horizon with Blink, BitstromWera, en-CA formats, animations and crash notifications off, glassy bar, metric weather, Tailscale, Ghostty, Neovim, Claude, Ardia and Hex |
| [cities.json](cities.json) | Elsewhen world clocks. The script keeps existing people labels for matching time zones. |

The Omarchy font command applies the font to Ghostty, foot, Kitty, Alacritty
and Fontconfig. The separate top-level Ghostty package belongs to other
platforms. Omarchy supplies the 9 pt size and the rest of the terminal settings.
The shell, monitor database and generated themes stay under Omarchy's control.
Update the scripts or city list when changing those preferences in the UI.
The repository omits contact names, monitor serials, account data, app histories,
clipboard contents and device pairings.

## Optional monitors

Run `./omarchy/monitors.sh` with the Samsung LS27FG51x on the left and the
KTC H27T27 on the right. It requires one of each model, saves 2560×1440
at 144 Hz and 99.97 Hz with 1× scaling, then reloads Hyprland. The original
machine also had an inactive second KTC profile at 75 Hz, 1×, position 2560×0.

## Optional hardware and apps

Review [extras](extras) before running `./install.sh --omarchy-extras`. It
links the entire optional group, including login entries. It installs no
binaries and enables no systemd units. Check the dependencies below first.

- Ardia Nightly uses `~/Applications/Ardia-Nightly.AppImage` and a separate
  data directory. The refresh hook restores the pacman include only if the
  repository file is already present.
- Monologue expects `~/.local/lib/monologue/monologue` and uses software
  encoding. Its saved camera is the OBSBOT Meet 2 with audio off. The OBSBOT
  Control preferences include manual white balance at 3500 K.
- The login entries start 1Password silently and restart UClip if enabled.
  UClip expects a mise-managed Go installation with `uclip` in its latest bin
  directory. Pair devices locally.
- The AirDrop receiver uses Owly, Hyprland dialogs and desktop notifications.
  It waits for Wi-Fi on `wlp4s0` to be idle and prompts for each transfer.
  Check the interface and radio settings on another computer before enabling it.

After installing and configuring the matching apps, enable only the services
you use. The commands below start the selected services immediately.

```sh
systemctl --user daemon-reload
systemctl --user enable --now airdrop-receiver.service
systemctl --user enable --now uclip.service
```

[system/etc](system/etc) contains reference copies for manual review. No
installer writes them into `/etc`. They include the Ardia package repository,
the 1Password browser list, the camera USB power rule and the Owly radio and
driver configuration. Review machine-specific settings and merge with any
existing files on the destination. The browser list includes a broad `chrome`
entry from the old Ardia AppImage setup. Check whether it is still needed.
