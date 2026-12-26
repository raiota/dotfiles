#!/usr/bin/env bash
# デスクトップ通知を出す。notify.sh と stop.sh から呼ばれる。
#   desktop-notify.sh <本文> <macOS のサウンド名>
# 通知を出せない環境では何もしない（hook を失敗させない）。

message="$1"
sound="$2"

# WSL では Windows の通知を出す。本文は環境変数で渡し、PowerShell のコードとして解釈させない
notify_windows() {
  CLAUDE_NOTIFY_MESSAGE="$message" WSLENV="${WSLENV:+$WSLENV:}CLAUDE_NOTIFY_MESSAGE" \
    powershell.exe -NoProfile -NonInteractive -Command '
      [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
      $xml = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
      $text = $xml.GetElementsByTagName("text")
      $text.Item(0).AppendChild($xml.CreateTextNode("Claude Code")) | Out-Null
      $text.Item(1).AppendChild($xml.CreateTextNode($env:CLAUDE_NOTIFY_MESSAGE)) | Out-Null
      $app = "{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe"
      [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
    '
}

case "$(uname -s)" in
  Darwin)
    osascript -e 'on run argv' -e 'display notification (item 1 of argv) with title "Claude Code"' -e 'end run' "$message"
    afplay "/System/Library/Sounds/${sound}.aiff"
    ;;
  Linux)
    if [ -n "${WSL_DISTRO_NAME:-}" ] && command -v powershell.exe >/dev/null 2>&1; then
      notify_windows
    elif command -v notify-send >/dev/null 2>&1; then
      notify-send "Claude Code" "$message"
    fi
    ;;
esac >/dev/null 2>&1

exit 0
