#!/usr/bin/env bash
# fa-cup.sh - show FA Cup final info for a given year (uses jq)
# Usage: ./fa-cup.sh 2003

set -euo pipefail

API_BASE="http://localhost:8000/final"

# ANSI colours
ESC="\033["
RESET="${ESC}0m"
BOLD="${ESC}1m"
TITLE_COLOR="${ESC}38;5;39m"
LABEL_COLOR="${ESC}38;5;220m"
VALUE_COLOR="${ESC}38;5;82m"
NOTE_COLOR="${ESC}38;5;203m"
BOX_COLOR="${ESC}38;5;250m"

# box drawing chars (UTF-8)
TL="┌"; TR="┐"; BL="└"; BR="┘"
H="─"; V="│"

# strip ANSI sequences
strip_ansi() {
  sed -E 's/\x1b\[[0-9;]*m//g'
}

# visible character length (handles UTF-8 multibyte)
visible_len() {
  local s="$1"
  # use wc -m on the ANSI-stripped string and trim whitespace
  local n
  n=$(printf '%s' "$s" | strip_ansi | wc -m)
  # remove spaces/newlines
  n=$(printf '%s' "$n" | tr -d '[:space:]')
  printf '%s' "$n"
}

# draw a horizontal line of n copies of H (prints H as-is; caller handles color)
draw_hline() {
  local n=$1 i
  for ((i=0;i<n;i++)); do
    printf "%b" "${H}"
  done
}

year_arg="${1:-}"
if [[ -z "$year_arg" ]]; then
  echo "Usage: $0 <year>" >&2
  exit 2
fi

json=$(curl -s "${API_BASE}/${year_arg}" || true)

if [[ -z "$json" ]] || ! echo "$json" | jq -e . >/dev/null 2>&1; then
  echo -e "${NOTE_COLOR}${BOLD}No data or invalid response from API for year ${year_arg}.${RESET}"
  exit 3
fi

# extract fields (fallback to empty string)
year=$(jq -r '.year // ""' <<<"$json")
winner=$(jq -r '.winner // ""' <<<"$json")
runner_up=$(jq -r '.runner_up // ""' <<<"$json")
score=$(jq -r '.score // ""' <<<"$json")
notes=$(jq -r '.notes // ""' <<<"$json")
venue=$(jq -r '.venue // ""' <<<"$json")
attendance=$(jq -r '.attendance // ""' <<<"$json")
replay_score=$(jq -r '.replay_score // ""' <<<"$json")
replay_venue=$(jq -r '.replay_venue // ""' <<<"$json")
replay_attendance=$(jq -r '.replay_attendance // ""' <<<"$json")

# plaintext lines for width calculation
lines_plain=()
lines_plain+=("Year: ${year}")
lines_plain+=("Winner: ${winner}")
lines_plain+=("Runner-up: ${runner_up}")
lines_plain+=("Score: ${score}")
[[ -n "$notes" ]] && lines_plain+=("Notes: ${notes}")
lines_plain+=("Venue: ${venue}")
lines_plain+=("Attendance: ${attendance}")
[[ -n "$replay_score" ]] && lines_plain+=("Replay score: ${replay_score}")
[[ -n "$replay_venue" ]] && lines_plain+=("Replay venue: ${replay_venue}")
[[ -n "$replay_attendance" ]] && lines_plain+=("Replay attendance: ${replay_attendance}")

# compute max visible content width (no ANSI)
maxlen=0
for l in "${lines_plain[@]}"; do
  len=$(visible_len "$l")
  (( len > maxlen )) && maxlen=$len
done

# padding inside box (left+right)
pad_lr=1
inner_width=$(( maxlen + pad_lr * 2 ))

title="FA Cup Final"
title_len=$(visible_len "$title")
left_title_pad=$(( pad_lr + (maxlen - title_len) / 2 ))
right_title_pad=$(( inner_width - title_len - left_title_pad ))

# --- print the box ---

# top border (use a loop to print H so UTF-8 is preserved)
printf "%b" "${BOX_COLOR}${TL}"
# keep BOX_COLOR active and draw H chars
printf "%b" "${BOX_COLOR}"
draw_hline "$inner_width"
# TR then reset
printf "%b\n" "${TR}${RESET}"

# title row
printf "%b" "${BOX_COLOR}${V}${RESET}"
printf "%*s" "$left_title_pad" ""
printf "%b%s%b" "${TITLE_COLOR}${BOLD}" "$title" "${RESET}"
printf "%*s" "$right_title_pad" ""
printf "%b\n" "${BOX_COLOR}${V}${RESET}"

# blank separator
printf "%b" "${BOX_COLOR}${V}${RESET}"
printf "%*s" "$inner_width" ""
printf "%b\n" "${BOX_COLOR}${V}${RESET}"

# content rows (coloured label/value; padding calculated from plaintext)
for plain in "${lines_plain[@]}"; do
  label="${plain%%:*}:"
  value="${plain#*: }"
  content_plain="${label} ${value}"
  content_len=$(visible_len "$content_plain")

  content_colored="${LABEL_COLOR}${BOLD}${label}${RESET} ${VALUE_COLOR}${value}${RESET}"

  printf "%b" "${BOX_COLOR}${V}${RESET}"
  printf "%*s" "$pad_lr" ""
  printf "%b" "${content_colored}"
  printf "%*s" "$(( inner_width - pad_lr - content_len ))" ""
  printf "%b\n" "${BOX_COLOR}${V}${RESET}"
done

# bottom border (same safe method)
printf "%b" "${BOX_COLOR}${BL}"
printf "%b" "${BOX_COLOR}"
draw_hline "$inner_width"
printf "%b\n" "${BR}${RESET}"

# trailing notes (outside the box)
if [[ -n "$notes" ]]; then
  printf "\n%bNote:%b %s\n" "${NOTE_COLOR}${BOLD}" "${RESET}" "${notes}"
fi
