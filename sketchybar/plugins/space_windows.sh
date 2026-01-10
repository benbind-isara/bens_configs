#!/usr/bin/env bash
# Ignore the forced hotload/update spam to reduce flicker/log noise
STATE_DIR="/tmp/sketchybar_state"
LOG_FILE="/tmp/sketchybar_events.log"
STATE_FILE="$STATE_DIR/workspace_last"

mkdir -p "$STATE_DIR"

if [ "$SENDER" = "forced" ]; then
  exit 0
fi

# Validate workspace ids and bail on out-of-range (>10) to avoid missing items
is_valid_ws() {
  case "$1" in
    ''|*[!0-9]*) return 1 ;;
    *) [ "$1" -ge 1 ] && [ "$1" -le 10 ] ;;
  esac
}

if [ "$SENDER" = "aerospace_workspace_change" ]; then
  if ! is_valid_ws "$AEROSPACE_FOCUSED_WORKSPACE"; then
    exit 0
  fi
  # Allow prev to be empty but skip if it's invalid numeric >10
  if [ -n "$AEROSPACE_PREV_WORKSPACE" ] && ! is_valid_ws "$AEROSPACE_PREV_WORKSPACE"; then
    exit 0
  fi
fi

# Dedup identical workspace change events (same prev/focused) to avoid repaint loops
CURRENT_STATE="${AEROSPACE_PREV_WORKSPACE:-none}:${AEROSPACE_FOCUSED_WORKSPACE:-none}"
LAST_STATE="$(cat "$STATE_FILE" 2>/dev/null)"
if [ "$SENDER" = "aerospace_workspace_change" ] && [ "$LAST_STATE" = "$CURRENT_STATE" ]; then
  exit 0
fi

log_evt() {
  printf "%s space_windows SENDER=%s prev=%s focused=%s name=%s\n" \
    "$(date +'%H:%M:%S')" "$SENDER" "$AEROSPACE_PREV_WORKSPACE" "$AEROSPACE_FOCUSED_WORKSPACE" "$NAME" >> "$LOG_FILE"
  echo "$CURRENT_STATE" > "$STATE_FILE"
}

source "$CONFIG_DIR/colors.sh"
AEROSPACE_FOCUSED_MONITOR=$(aerospace list-monitors --focused | awk '{print $1}')
AEROSAPCE_WORKSPACE_FOCUSED_MONITOR=$(aerospace list-workspaces --monitor focused --empty no)
AEROSPACE_EMPTY_WORKESPACE=$(aerospace list-workspaces --monitor focused --empty)
reload_workspace_icon() {
  # echo reload_workspace_icon "$@" >> ~/aaaa
  # only reload for tracked workspaces
  if ! is_valid_ws "$1"; then
    return
  fi
  apps=$(aerospace list-windows --workspace "$1" | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')
  icon_strip=" "
  if [ "${apps}" != "" ]; then
    while read -r app
    do
      icon_strip+=" $($CONFIG_DIR/plugins/icon_map.sh "$app")"
    done <<< "${apps}"
  else
    icon_strip=" —"
  fi
  sketchybar --set space.$1 label="$icon_strip"
}
if [ "$SENDER" = "aerospace_workspace_change" ]; then
  log_evt
  # if [ $i = "$FOCUSED_WORKSPACE" ]; then
  #   sketchybar --set space.$FOCUSED_WORKSPACE background.drawing=on
  # else
  #   sketchybar --set space.$FOCUSED_WORKSPACE background.drawing=off
  # fi
  #echo 'space_windows_change: '$AEROSPACE_FOCUSED_WORKSPACE >> ~/aaaa
  #echo space: $space >> ~/aaaa
  #space="$(echo "$INFO" | jq -r '.space')"
  #apps="$(echo "$INFO" | jq -r '.apps | keys[]')"
  # apps=$(aerospace list-windows --workspace $AEROSPACE_FOCUSED_WORKSPACE | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')d
  #
  # icon_strip=" "
  # if [ "${apps}" != "" ]; then
  #   while read -r app
  #   do
  #     icon_strip+=" $($CONFIG_DIR/plugins/icon_map.sh "$app")"
  #   done <<< "${apps}"
  # else
  #   icon_strip=" —"
  # fi
  reload_workspace_icon "$AEROSPACE_PREV_WORKSPACE"
  reload_workspace_icon "$AEROSPACE_FOCUSED_WORKSPACE"
  #sketchybar --animate sin 10 --set space.$space label="$icon_strip"
  # current workspace space border color
  sketchybar --set space.$AEROSPACE_FOCUSED_WORKSPACE icon.highlight=true \
                         label.highlight=true \
                         background.border_color=$GREY
  # prev workspace space border color
  if [ -n "$AEROSPACE_PREV_WORKSPACE" ] && is_valid_ws "$AEROSPACE_PREV_WORKSPACE"; then
    sketchybar --set space.$AEROSPACE_PREV_WORKSPACE icon.highlight=false \
                           label.highlight=false \
                           background.border_color=$BACKGROUND_2
  fi

  # if [ "$AEROSPACE_FOCUSED_WORKSPACE" -gt 3 ]; then
  #   sketchybar --animate sin 10 --set space.$AEROSPACE_FOCUSED_WORKSPACE display=1
  #   sketchybar --animate sin 10 --set space.$AEROSPACE_FOCUSED_WORKSPACEdisplay=$DISPLAY_ID
  # fi
  ## focused 된 모니터에 space 상태 보이게 설정
  for i in $AEROSAPCE_WORKSPACE_FOCUSED_MONITOR; do
    # sketchybar --set space.$i display=1
    sketchybar --set space.$i display=$DISPLAY_ID
  done

  for i in $AEROSPACE_EMPTY_WORKESPACE; do
    # sketchybar --set space.$i display=1
    sketchybar --set space.$i display=$DISPLAY_ID
  done

  # sketchybar --set space.$AEROSPACE_FOCUSED_WORKSPACE display=1
  sketchybar --set space.$AEROSPACE_FOCUSED_WORKSPACE display=$DISPLAY_ID

fi