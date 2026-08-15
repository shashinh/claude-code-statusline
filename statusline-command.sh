#!/usr/bin/env bash
# Claude Code status line
# Line 1: cwd, git repo/branch
# Line 2: model, context usage, session cost, 5h usage
# Uses native terminal colors only (no 256-color/truecolor codes, no icons).

input=$(cat)

cwd=$(printf '%s' "$input" | jq -r '.workspace.current_dir')
transcript_path=$(printf '%s' "$input" | jq -r '.transcript_path // empty')
model=$(printf '%s' "$input" | jq -r '.model.display_name')
used_pct=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty')
five_hour_pct=$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')

# --- Directory (shortened with ~) ---
dir_display=${cwd/#$HOME/\~}

# --- Git repo/branch (skip optional locks, stay fast) ---
git_info=""
if git -C "$cwd" --no-optional-locks rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null)
    if [ -z "$branch" ]; then
        branch=$(git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
    fi
    repo=$(printf '%s' "$input" | jq -r '.workspace.repo.name // empty')
    if [ -z "$repo" ]; then
        repo=$(basename "$(git -C "$cwd" --no-optional-locks rev-parse --show-toplevel 2>/dev/null)")
    fi
    if [ -n "$repo" ] && [ -n "$branch" ]; then
        git_info="${repo} (${branch})"
    elif [ -n "$branch" ]; then
        git_info="${branch}"
    fi
fi

# --- Session cost (sum costUSD entries from the transcript) ---
cost=""
if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
    cost=$(jq -s '[.[].costUSD? // 0] | add' "$transcript_path" 2>/dev/null)
fi

# --- Render a percentage as a short terminal-style progress bar ---
bar_width=10
progress_bar() {
    local pct="$1"
    local filled
    filled=$(awk -v p="$pct" -v w="$bar_width" 'BEGIN{f=int((p*w/100)+0.5); if(f<0)f=0; if(f>w)f=w; print f}')
    local empty=$((bar_width - filled))
    local filled_str empty_str
    filled_str=$(printf '%*s' "$filled" '' | tr ' ' '#')
    empty_str=$(printf '%*s' "$empty" '' | tr ' ' '-')
    printf '[%s%s]' "$filled_str" "$empty_str"
}

# --- Colors: native terminal ANSI (dim variants for a status line) ---
DIM=$(printf '\033[2m')
RESET=$(printf '\033[0m')
CYAN=$(printf '\033[2;36m')
GREEN=$(printf '\033[2;32m')
YELLOW=$(printf '\033[2;33m')
MAGENTA=$(printf '\033[2;35m')
BLUE=$(printf '\033[2;34m')

# --- Line 1: cwd + git ---
line1="${CYAN}${dir_display}${RESET}"
if [ -n "$git_info" ]; then
    line1="${line1}${DIM}  ${RESET}${GREEN}${git_info}${RESET}"
fi

# --- Line 2: model, context, cost, 5h usage ---
line2="${MAGENTA}${model}${RESET}"

if [ -n "$used_pct" ]; then
    line2="${line2}${DIM}  ${RESET}${YELLOW}ctx $(progress_bar "$used_pct") $(printf '%.0f' "$used_pct")%${RESET}"
fi

if [ -n "$cost" ] && [ "$cost" != "null" ]; then
    line2="${line2}${DIM}  ${RESET}${GREEN}\$$(printf '%.2f' "$cost")${RESET}"
fi

if [ -n "$five_hour_pct" ]; then
    line2="${line2}${DIM}  ${RESET}${BLUE}5h $(progress_bar "$five_hour_pct") $(printf '%.0f' "$five_hour_pct")%${RESET}"
fi

printf '%s\n%s' "$line1" "$line2"
