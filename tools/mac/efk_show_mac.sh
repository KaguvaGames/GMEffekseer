#!/bin/bash
# Renders the showcase's film on the Mac, after efk_mac_run.sh has built it: pictures in the runner's save folder, effekseer_show/
#     bash tools/mac/efk_show_mac.sh seal|duel|castle|fountains|wood|lances|swords|light
D=/tmp/gmeffekseer_mac_run/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1); L=/tmp/gmeffekseer_mac_run/show.log
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/effekseer_show"; rm -rf "$S"; rm -f "$L"
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$L" --stderr "$L" --env GMEFFEKSEER_SHOW=${1:-seal} --args -game "$D"
sleep 4; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; grep -q "ERROR in action" "$L" && break; sleep 1; done
grep -A9 "ERROR in action" "$L" | head -12; pkill -f "game $D"; echo "film done"
