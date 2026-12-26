#!/usr/bin/env bash
# Claude Code - Notification hook
#
# stdin JSON shape:
#   { "type": "notification", "message": "...", "hook_event_name": "Notification" }
# Matchers: permission_prompt | idle_prompt | auth_success | elicitation_dialog

# herdr のペインの中では、エージェントが止まった・終わったことを herdr が知らせる
# （~/.config/herdr/config.toml の [ui.toast] と音）ので、二重に鳴らさない
[ "${HERDR_ENV:-}" = "1" ] && exit 0

exec bash "$(dirname "$0")/desktop-notify.sh" "通知があります" Ping
