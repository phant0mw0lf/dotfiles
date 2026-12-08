#!/bin/bash
input=$(cat)

export CLAUDE_MODEL=$(echo "$input" | jq -r '.model.display_name // "?"')
export CLAUDE_SESSION=$(echo "$input" | jq -r '.session_name // empty // .session_id[:8]')
export CLAUDE_CONTEXT=$(printf '%s%%' "$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)")
raw_tokens=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // empty')
if [ -n "$raw_tokens" ] && [ "$raw_tokens" -ge 1000 ] 2>/dev/null; then
  export CLAUDE_TOKENS=$(awk "BEGIN { printf \"%.1fk tkns\", $raw_tokens/1000 }")
elif [ -n "$raw_tokens" ]; then
  export CLAUDE_TOKENS="${raw_tokens} tkns"
else
  export CLAUDE_TOKENS=""
fi

# Rough session cost. On a subscription this is the API-equivalent price, not a bill.
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')
export CLAUDE_COST=""
[ -n "$cost" ] && CLAUDE_COST=$(printf '$%.2f' "$cost")

# Account of this session: the profile (from the config directory, see claude-profile)
# and the login actually stored there. "!!" marks a login whose plan does not match the
# profile, for example a Max login inside the enterprise directory.
case "${CLAUDE_CONFIG_DIR:-}" in
  "") profile=max account_file="$HOME/.claude.json" ;;
  *) profile="${CLAUDE_CONFIG_DIR##*/.claude-}" account_file="$CLAUDE_CONFIG_DIR/.claude.json" ;;
esac
email=$(jq -r '.oauthAccount.emailAddress // empty' "$account_file" 2>/dev/null)
plan=$(jq -r '.oauthAccount.organizationType // empty' "$account_file" 2>/dev/null)
case "$plan" in
  "") export CLAUDE_ACCOUNT="${profile} not logged in" ;;
  *"$profile"*) export CLAUDE_ACCOUNT="${profile} ${email}" ;;
  *) export CLAUDE_ACCOUNT="${profile} ${email} !! ${plan}" ;;
esac

STARSHIP_SHELL= starship prompt
