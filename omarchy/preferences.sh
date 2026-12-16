#!/usr/bin/env bash
# Run inside an Omarchy session after linking the desktop package.
set -euo pipefail
cd -- "$(dirname -- "$0")"

# Keep the installed version's config templates and change just these settings.
[[ -f "$HOME/.config/omarchy/shell.json" ]] || { echo "Run inside Omarchy" >&2; exit 1; }
if ! fc-list : family | grep -Fi 'BitstromWera Nerd Font' >/dev/null; then
  echo "Install ttf-bitstream-vera-mono-nerd before restoring the font" >&2
  exit 1
fi
omarchy theme set last-horizon
omarchy theme bg set "$HOME/.local/state/omarchy/current/theme/backgrounds/2-blink.webp"
omarchy font set 'BitstromWera Nerd Font'
omarchy region formats en-CA
omarchy toggle animations off
if ! omarchy toggle enabled crash-capture-off; then
  omarchy toggle crash capture
fi

omarchy bar background glassy
omarchy bar set omarchy.weather unit metric
# Match cities by zone and preserve local contact labels on re-apply.
cities=$(jq -c --slurpfile saved cities.json '
  [.bar.layout[][] | select(.id == "omarchy.elsewhen") | .cities[]?] as $old
  | $saved[0] | map(. as $city |
      (first($old[] | select(.zone == $city.zone) | {people} | select(.people != null)) // {}) + $city)
' "$HOME/.config/omarchy/shell.json")
omarchy bar set omarchy.elsewhen cities "$cities" --json
if command -v tailscale >/dev/null; then
  omarchy bar put omarchy.tailscale --after omarchy.tray
fi

omarchy default terminal ghostty
omarchy default editor nvim
if omarchy default agent --installed claude; then
  omarchy default agent --select claude
fi
if command -v ardia >/dev/null; then
  xdg-mime default ardia.desktop text/html x-scheme-handler/{http,https,about,unknown}
fi
if command -v hex >/dev/null; then
  omarchy dictation use hex
  # Keep all other mode settings and append the custom transformation once.
  settings=$(hex settings get dictation_processing.default_mode | jq -ec '
    .transformations |= ((. // []) |
       if index("lowercase-except-acronyms") then . else . + ["lowercase-except-acronyms"] end)
    | {"dictation_processing.default_mode": .}')
  hex settings apply - <<<"$settings" >/dev/null
fi
