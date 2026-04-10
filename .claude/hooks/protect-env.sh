#!/bin/bash
# protect-env.sh — 攔截所有對 .env 檔案的存取
#
# PreToolUse hook: 在 Read/Edit/Write/Bash/Grep/Glob 執行前檢查
# 若目標為 .env 或 .env.* 則拒絕操作
#
# 需要: jq (brew install jq)

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name')

# 取得檔案路徑（Read/Edit/Write/Grep/Glob）
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty' 2>/dev/null)

# 取得 Bash 指令
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

deny() {
  cat <<DENY_JSON
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "$1"
  }
}
DENY_JSON
  exit 0
}

# 檢查檔案路徑是否指向 .env
if [[ -n "$FILE_PATH" ]]; then
  BASENAME=$(basename "$FILE_PATH")
  if [[ "$BASENAME" == ".env" || "$BASENAME" == .env.* ]]; then
    deny "Blocked: .env files contain sensitive data (API keys, secrets)"
  fi
fi

# 檢查 Bash 指令是否存取 .env
if [[ "$TOOL_NAME" == "Bash" && -n "$COMMAND" ]]; then
  if echo "$COMMAND" | grep -qE '(cat|head|tail|less|more|vim?|nano|source|sed|awk|cp|mv|rm|echo.*>)\s+.*\.env'; then
    deny "Blocked: shell command targets .env file"
  fi
fi

# 放行其他操作
exit 0
