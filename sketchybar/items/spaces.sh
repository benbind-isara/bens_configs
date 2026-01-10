#!/bin/sh
#SPACE_ICONS=("1" "2" "3" "4")

# Destroy space on right click, focus space on left click.
# New space by left clicking separator (>)

sketchybar --add event aerospace_workspace_change
#echo $(aerospace list-workspaces --monitor 1 --visible no --empty no) >> ~/aaaa

# for m in $(aerospace list-monitors | awk '{print $1}'); do
  # clean existing space items so ordering stays strict
  sketchybar --remove '/space\..*/'
  WORKSPACES=$(aerospace list-workspaces --all | tr ' ' '\n' | grep -E '^[0-9]+$' | sort -n | head -n 10)
  ORDER=""
  for i in $WORKSPACES; do
    sid=$i
    space=(
      space="$sid"
      icon="$sid"
      icon.highlight_color=$RED
      icon.padding_left=10
      icon.padding_right=10
      display=1
      display=$DISPLAY_ID
      padding_left=2
      padding_right=2
      label.padding_right=20
      label.color=$GREY
      label.highlight_color=$WHITE
      label.font="sketchybar-app-font:Regular:16.0"
      label.y_offset=-1
      background.color=$BACKGROUND_1
      background.border_color=$BACKGROUND_2
      script="$PLUGIN_DIR/space.sh"
    )
    sketchybar --add space space.$sid left \
               --set space.$sid "${space[@]}" \
               --subscribe space.$sid mouse.clicked
    apps=$(aerospace list-windows --workspace $sid | awk -F'|' '{gsub(/^ *| *$/, "", $2); print $2}')
    icon_strip=" "
    if [ "${apps}" != "" ]; then
      while read -r app
      do
        icon_strip+=" $($CONFIG_DIR/plugins/icon_map.sh "$app")"
      done <<< "${apps}"
    else
      icon_strip=" —"
    fi
    sketchybar --set space.$sid label="$icon_strip"
    ORDER="$ORDER space.$sid"
  done
  # enforce left-to-right ordering of spaces plus creator
  sketchybar --reorder $ORDER space_creator

  for i in $(aerospace list-workspaces --empty | tr ' ' '\n' | grep -E '^[0-9]+$' | sort -n | head -n 10); do
    sketchybar --set space.$i display=0
    sketchybar --set space.$i display=$DISPLAY_ID
  done

# done
space_creator=(
  icon=􀆊
  icon.font="$FONT:Heavy:16.0"
  padding_left=10
  padding_right=8
  label.drawing=off
  display=1
  display=$DISPLAY_ID
  #click_script='yabai -m space --create'
  script="$PLUGIN_DIR/space_windows.sh"
  #script="$PLUGIN_DIR/aerospace.sh"
  icon.color=$WHITE
)
# sketchybar --add item space_creator left               \
#            --set space_creator "${space_creator[@]}"   \
#            --subscribe space_creator space_windows_change
sketchybar --add item space_creator left               \
           --set space_creator "${space_creator[@]}"   \
           --subscribe space_creator aerospace_workspace_change
# sketchybar  --add item change_windows left \
#             --set change_windows script="$PLUGIN_DIR/change_windows.sh" \
#             --subscribe change_windows space_changes
