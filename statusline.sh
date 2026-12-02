#!/bin/bash
# One line: model effort  dir (branch)  ctx%  $cost  5h% 7d% reset
IFS=$'\x1f' read -r MODEL EFFORT DIR PCT COST FIVE SEVEN RESET_H < <(jq -r '[
  .model.display_name, .effort.level // "", .workspace.current_dir,
  (.context_window.used_percentage // 0 | floor), (.cost.total_cost_usd // 0),
  ((.rate_limits.five_hour.used_percentage // empty | floor) // ""),
  ((.rate_limits.seven_day.used_percentage // empty | floor) // ""),
  ((((.rate_limits.seven_day.resets_at // empty) - now) / 3600 | floor) // "")
] | map(tostring) | join("\u001f")')

C='\033[36m'; Y='\033[33m'; G='\033[32m'; R='\033[31m'; D='\033[2m'; X='\033[0m'

if   [ "$PCT" -ge 90 ]; then PC=$R
elif [ "$PCT" -ge 70 ]; then PC=$Y
else PC=$G; fi

# ponytail: account isn't in the statusline JSON, so read the signed-in email from ~/.claude.json
ACCT=$(jq -r '.oauthAccount.emailAddress // "" | split("@")[0]' ~/.claude.json 2>/dev/null)

OUT="${C}${MODEL}${X}${EFFORT:+ ${D}${EFFORT}${X}}${ACCT:+  ${D}@${ACCT}${X}}  ${DIR##*/}"
BRANCH=$(git -C "$DIR" branch --show-current 2>/dev/null)
[ -n "$BRANCH" ] && OUT+=" ${D}(${BRANCH})${X}"
OUT+="  ${PC}ctx ${PCT}%${X}  ${Y}\$$(printf '%.2f' "$COST")${X}"
[ -n "$FIVE" ] && OUT+="  5h ${FIVE}%"
if [ -n "$SEVEN" ]; then
  OUT+="  7d ${SEVEN}%"
  if [ -n "$RESET_H" ]; then
    ((RESET_H < 0)) && RESET_H=0
    REM="$((RESET_H % 24))h"; ((RESET_H >= 24)) && REM="$((RESET_H / 24))d$REM"
    OUT+=" ${D}${REM}${X}"
  fi
fi
echo -e "$OUT"
