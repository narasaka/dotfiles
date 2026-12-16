#!/usr/bin/env bash
# Match the two monitors by model and let Omarchy look up their identities.
set -euo pipefail
monitors=$(hyprctl -j monitors)
connector() {
  jq -er --arg model "$1" '
    [.[] | select(.model == $model)] |
    if length == 1 then .[0].name else error("Expected one " + $model) end
  ' <<<"$monitors"
}
left=$(connector LS27FG51x)
right=$(connector H27T27)
omarchy hyprland monitor persist "$left" 1 2560x1440@144 0x0
omarchy hyprland monitor persist "$right" 1 2560x1440@99.97 2560x0
hyprctl reload
hyprctl configerrors
