#!/usr/bin/env bash
# Claude Code - Stop hook
#
# stdin JSON shape:
#   { "hook_event_name": "Stop", "stop_hook_active": true }

# herdr のペインの中では、エージェントが止まった・終わったことを herdr が知らせる
# （~/.config/herdr/config.toml の [ui.toast] と音）ので、二重に鳴らさない
[ "${HERDR_ENV:-}" = "1" ] && exit 0

exec bash "$(dirname "$0")/desktop-notify.sh" "作業が完了しました" Hero
