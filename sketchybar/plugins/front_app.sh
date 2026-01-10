#!/bin/sh

# Some events send additional information specific to the event in the $INFO
# variable. E.g. the front_app_switched event sends the name of the newly
# focused application in the $INFO variable:
# https://felixkratz.github.io/SketchyBar/config/events#events-and-scripting
#

STATE_DIR="/tmp/sketchybar_state"
LOG_FILE="/tmp/sketchybar_events.log"
STATE_FILE="$STATE_DIR/front_app_last"

mkdir -p "$STATE_DIR"

if [ "$SENDER" = "front_app_switched" ]; then
  LAST_INFO="$(cat "$STATE_FILE" 2>/dev/null)"
  if [ "$LAST_INFO" = "$INFO" ]; then
    exit 0
  fi
  printf "%s front_app SENDER=%s info=%s\n" "$(date +'%H:%M:%S')" "$SENDER" "$INFO" >> "$LOG_FILE"
  echo "$INFO" > "$STATE_FILE"
  WORKSPACE_FOCUSED="$(aerospace list-workspaces --focused)"
  case "$WORKSPACE_FOCUSED" in
    ''|*[!0-9]*) exit 0 ;;
    *) if [ "$WORKSPACE_FOCUSED" -gt 10 ]; then exit 0; fi ;;
  esac
  sketchybar --set "$NAME" label="$INFO" icon.background.image="app.$INFO" icon.background.image.scale=0.8

  apps=$(aerospace list-windows --workspace "$WORKSPACE_FOCUSED" | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')

  icon_strip=" "
  if [ "${apps}" != "" ]; then
    while read -r app
    do
      icon_strip+=" $($CONFIG_DIR/plugins/icon_map.sh "$app")"
    done <<< "${apps}"
  else
    icon_strip=" —"
  fi
  sketchybar --set space.$WORKSPACE_FOCUSED label="$icon_strip"
fi
