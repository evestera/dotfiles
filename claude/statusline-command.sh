#!/bin/sh
# Claude Code status line — inspired by the pure Zsh prompt theme
input=$(cat)

# for debugging:
# printf '%s' "$input" | jq . > /tmp/claude-statusline-input.json

# ANSI color helpers
# Dim variants for labels, bright variants for data values
dim=$'\033[2m'
reset=$'\033[0m'
# Labels (dim)
cyan_dim=$'\033[2;36m'
yellow_dim=$'\033[2;33m'
green_dim=$'\033[2;32m'
magenta_dim=$'\033[2;35m'
blue_dim=$'\033[2;34m'
# Data (bright/bold)
cyan_bright=$'\033[1;36m'
yellow_bright=$'\033[1;33m'
green_bright=$'\033[1;32m'
magenta_bright=$'\033[1;35m'
blue_bright=$'\033[1;34m'
white_bright=$'\033[1;37m'

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
# Abbreviate $HOME to ~
home="$HOME"
display_cwd="${cwd#$home}"
if [ "$display_cwd" != "$cwd" ]; then
  display_cwd="~$display_cwd"
fi

model=$(echo "$input" | jq -r '.model.display_name // empty')

# Git branch and diff stat (skip optional locks to avoid conflicts with running git operations)
branch=""
git_stat=""
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
  # Summarise staged + unstaged changes as +added/-removed line counts
  stat_raw=$(git -C "$cwd" --no-optional-locks diff --numstat 2>/dev/null)
  stat_staged=$(git -C "$cwd" --no-optional-locks diff --cached --numstat 2>/dev/null)
  added=0; removed=0
  while IFS=$(printf '\t') read -r a r _rest; do
    case "$a" in ''|-) ;; *) added=$((added + a)) ;; esac
    case "$r" in ''|-) ;; *) removed=$((removed + r)) ;; esac
  done <<EOF
$stat_raw
$stat_staged
EOF
  if [ "$added" -gt 0 ] || [ "$removed" -gt 0 ]; then
    git_stat="+${added}/-${removed}"
  fi
fi

# Context usage
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
ctx_info=""
if [ -n "$used" ]; then
  ctx_info=" ${yellow_dim}ctx:${reset}${yellow_bright}$(printf '%.0f' "$used")%${reset}"
fi

# Session cost
cost_info=""
cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')
if [ -n "$cost" ]; then
  cost_info=" ${green_dim}cost:${reset}${green_bright}\$$(printf '%.3f' "$cost")${reset}"
fi

# Weekly quota usage
week_info=""
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
if [ -n "$week" ]; then
  week_info=" ${magenta_dim}7d:${reset}${magenta_bright}$(printf '%.0f' "$week")%${reset}"
fi

# 5-hour session usage with reset time
five_info=""
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_resets=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
if [ -n "$five" ]; then
  five_pct="${blue_bright}$(printf '%.0f' "$five")%${reset}"
  if [ -n "$five_resets" ]; then
    # Format the reset time as HH:MM in local time
    reset_time=$(date -d "@$five_resets" +%H:%M 2>/dev/null)
    five_info=" ${blue_dim}5h:${reset}${five_pct}${blue_dim} resets:${reset}${blue_bright}${reset_time}${reset}"
  else
    five_info=" ${blue_dim}5h:${reset}${five_pct}"
  fi
fi

# Assemble the line
printf "${cyan_bright}%s${reset}" "$display_cwd"
if [ -n "$branch" ]; then
  printf "  ${green_bright}%s${reset}" "$branch"
  if [ -n "$git_stat" ]; then
    printf " ${yellow_dim}%s${reset}" "$git_stat"
  fi
fi
if [ -n "$model" ]; then
  printf "  ${dim}%s${reset}" "$model"
fi
printf '%s%s%s%s' "$ctx_info" "$cost_info" "$week_info" "$five_info"
