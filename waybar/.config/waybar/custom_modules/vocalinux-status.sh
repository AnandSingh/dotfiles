#!/usr/bin/env bash
# Continuous Waybar status stream for Vocalinux: no polling process per frame.
set -u

runtime_dir=${XDG_RUNTIME_DIR:-/run/user/$UID}
state_file="$runtime_dir/vocalinux-waybar-state"
polish_state_file="$runtime_dir/vocalinux-polish-mode"
default_mode_file="${XDG_CONFIG_HOME:-$HOME/.config}/vocalinux/polish-mode"
recording_frames=('▁▂▄▆▄▂▁' '▂▄▆█▆▄▂' '▄▆█▆█▆▄' '▂▄▆█▆▄▂')
processing_frames=('▁▃▅▇▅▃▁' '▃▅▇▅▇▅▃' '▅▇▅▃▅▇▅' '▃▅▇▅▇▅▃')
starting_frames=('·  ' '·· ' '···' ' ··' '  ·')
last_state=''
frame=0

emit() {
    printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$1" "$2" "$3"
}

while :; do
    if ! systemctl --user --quiet is-active vocalinux.service; then
        state=error
    elif [[ -r "$state_file" ]]; then
        read -r state < "$state_file" || state=idle
    else
        state=idle
    fi

    mode=$(cat "$polish_state_file" 2>/dev/null || cat "$default_mode_file" 2>/dev/null || printf 'polished')

    case "$state" in
        listening)
            emit "${recording_frames[frame % ${#recording_frames[@]}]}" recording "Listening ($mode) — release F10 to transcribe"
            frame=$((frame + 1))
            sleep 0.12
            ;;
        starting)
            emit "${starting_frames[frame % ${#starting_frames[@]}]}" starting 'Opening microphone…'
            frame=$((frame + 1))
            sleep 0.18
            ;;
        processing)
            if [[ $mode == polished ]]; then
                tooltip='Transcribing on devserver-aks, then polishing privately…'
            else
                tooltip='Transcribing raw on devserver-aks…'
            fi
            emit "${processing_frames[frame % ${#processing_frames[@]}]}" processing "$tooltip"
            frame=$((frame + 1))
            sleep 0.14
            ;;
        error)
            if [[ "$last_state" != error ]]; then
                emit '!' error 'Vocalinux service is not running'
            fi
            frame=0
            sleep 1
            ;;
        *)
            if [[ "$last_state" != idle ]]; then
                emit '' idle "F10: $mode dictation · Shift+F10: raw"
            fi
            frame=0
            sleep 0.4
            ;;
    esac
    last_state=$state
done
