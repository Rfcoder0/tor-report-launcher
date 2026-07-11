#!/usr/bin/env bash
# Open the CIA's official reporting page in Tor Browser.
# This script intentionally does NOT fill in or submit the report form.

set -Eeuo pipefail
IFS=$'\n\t'
umask 077

readonly CIA_ONION_HOST='ciadotgov4sjwlzihbbgxnqg3xiyrg7so2r2o3lt5wz5ypk4sxyjstad.onion'
readonly CIA_REPORT_URL="http://${CIA_ONION_HOST}/report-information/"
readonly CIA_SOURCE_URL='https://www.cia.gov/stories/story/cias-latest-layer-an-onion-site/'

log()  { printf '%s\n' "$*" >&2; }
die()  { log "Error: $*"; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

usage() {
  cat <<EOF_USAGE
Usage: $(basename "$0") [OPTION]

Safely opens the CIA's official Report Information page in Tor Browser.
It does not automate, populate, or submit any report.

Options:
  --check       Check whether the official onion service is reachable through
                an already-running local Tor SOCKS proxy (ports 9150 or 9050).
  --draft       Create an ephemeral report-outline file in memory-backed storage.
  --print       Print the official onion reporting URL and exit.
  --help        Show this help.

Optional environment variable:
  TOR_BROWSER_BIN=/path/to/start-tor-browser.desktop

Official source for the onion address:
  ${CIA_SOURCE_URL}
EOF_USAGE
}

is_wsl() {
  grep -qiE '(microsoft|wsl)' /proc/version 2>/dev/null
}

is_tails() {
  [[ -r /etc/os-release ]] && grep -qE '^ID=tails$' /etc/os-release
}

tcp_open() {
  local host=$1 port=$2
  timeout 1 bash -c "</dev/tcp/${host}/${port}" >/dev/null 2>&1
}

find_socks_port() {
  local port
  for port in 9150 9050; do
    if tcp_open 127.0.0.1 "$port"; then
      printf '%s\n' "$port"
      return 0
    fi
  done
  return 1
}

check_onion() {
  have curl || die "curl is required for --check."

  local port
  port=$(find_socks_port) || die \
    "No local Tor SOCKS proxy detected on 127.0.0.1:9150 or :9050. Start Tor Browser (or Tor) first."

  log "Using local Tor SOCKS proxy on port ${port}."
  if curl \
      --silent --show-error --fail \
      --connect-timeout 30 --max-time 90 \
      --socks5-hostname "127.0.0.1:${port}" \
      --output /dev/null \
      "$CIA_REPORT_URL"; then
    log "The official CIA onion reporting page is reachable through Tor."
  else
    die "The onion page could not be reached. Check Tor connectivity or bridges, then retry."
  fi
}

create_draft() {
  local base draft
  if [[ -d /dev/shm && -w /dev/shm ]]; then
    base=/dev/shm
  else
    base=${TMPDIR:-/tmp}
  fi

  draft=$(mktemp "${base%/}/cia-report-outline.XXXXXX.txt")
  chmod 600 "$draft"
  cat >"$draft" <<'EOF_DRAFT'
CIA REPORT OUTLINE — LOCAL DRAFT ONLY

Do not include identifying information unless you intentionally want a response.
Review files for metadata before attaching them.

1. Summary

2. What happened / what you know

3. When and where

4. How you learned it

5. People, organizations, systems, or locations involved

6. Evidence available

7. Urgency or immediate risk

8. Safe way to contact you (optional)

EOF_DRAFT

  log "Created temporary draft: $draft"
  log "Delete it securely when finished; on Tails, do not move it into Persistent Storage unless intended."

  if [[ -n ${EDITOR:-} ]] && have "$EDITOR"; then
    "$EDITOR" "$draft"
  elif have nano; then
    nano "$draft"
  elif have vi; then
    vi "$draft"
  fi
}

launch_linux_tor_browser() {
  local candidate

  if [[ -n ${TOR_BROWSER_BIN:-} ]]; then
    [[ -x $TOR_BROWSER_BIN ]] || die "TOR_BROWSER_BIN is not executable: $TOR_BROWSER_BIN"
    "$TOR_BROWSER_BIN" --detach "$CIA_REPORT_URL" >/dev/null 2>&1 &
    disown || true
    return 0
  fi

  # Common Tor Browser and Tails launcher locations.
  local candidates=(
    "$HOME/.local/share/torbrowser/tbb/x86_64/tor-browser/Browser/start-tor-browser.desktop"
    "$HOME/.local/share/torbrowser/tbb/x86_64/tor-browser/Browser/start-tor-browser"
    "$HOME/tor-browser/Browser/start-tor-browser.desktop"
    "$HOME/tor-browser/Browser/start-tor-browser"
    "/opt/tor-browser/Browser/start-tor-browser.desktop"
    "/opt/tor-browser/Browser/start-tor-browser"
    "/usr/local/lib/tor-browser/Browser/start-tor-browser.desktop"
    "/usr/local/lib/tor-browser/Browser/start-tor-browser"
  )

  for candidate in "${candidates[@]}"; do
    if [[ -x $candidate ]]; then
      "$candidate" --detach "$CIA_REPORT_URL" >/dev/null 2>&1 &
      disown || true
      return 0
    fi
  done

  if have start-tor-browser.desktop; then
    start-tor-browser.desktop --detach "$CIA_REPORT_URL" >/dev/null 2>&1 &
    disown || true
    return 0
  fi

  if have tor-browser; then
    tor-browser "$CIA_REPORT_URL" >/dev/null 2>&1 &
    disown || true
    return 0
  fi

  # Tails routes its browser launcher through Tor. Avoid this fallback elsewhere.
  if is_tails && have xdg-open; then
    xdg-open "$CIA_REPORT_URL" >/dev/null 2>&1 &
    disown || true
    return 0
  fi

  if have torbrowser-launcher; then
    log "Tor Browser is not installed yet; starting torbrowser-launcher."
    log "After installation, paste this exact address into Tor Browser:"
    log "$CIA_REPORT_URL"
    torbrowser-launcher >/dev/null 2>&1 &
    disown || true
    return 0
  fi

  return 1
}

launch_wsl_tor_browser() {
  local exe=''

  if [[ -n ${TOR_BROWSER_BIN:-} ]]; then
    [[ -x $TOR_BROWSER_BIN ]] || die "TOR_BROWSER_BIN is not executable: $TOR_BROWSER_BIN"
    exe=$TOR_BROWSER_BIN
  else
    # Search only for a Windows executable inside a directory explicitly named Tor Browser.
    exe=$(find /mnt/c/Users -maxdepth 7 -type f \
      -ipath '*/Tor Browser/Browser/firefox.exe' -print -quit 2>/dev/null || true)
  fi

  [[ -n $exe ]] || return 1
  "$exe" "$CIA_REPORT_URL" >/dev/null 2>&1 &
  disown || true
}

main() {
  case ${1:-} in
    --help|-h) usage; exit 0 ;;
    --print) printf '%s\n' "$CIA_REPORT_URL"; exit 0 ;;
    --check) check_onion; exit 0 ;;
    --draft) create_draft ;;
    '') ;;
    *) usage >&2; die "Unknown option: $1" ;;
  esac

  [[ ${EUID:-$(id -u)} -ne 0 ]] || die "Do not run Tor Browser as root. Run this as your normal user."

  log "Opening the official CIA reporting page in Tor Browser."
  log "This script will not fill or submit the form."

  if is_wsl; then
    launch_wsl_tor_browser || die \
      "Windows Tor Browser was not found. Install it from the Tor Project, then set TOR_BROWSER_BIN to its Browser/firefox.exe path. Do not open the onion URL in your default Windows browser."
  else
    launch_linux_tor_browser || die \
      "Tor Browser was not found. Install and verify Tor Browser from the Tor Project, or set TOR_BROWSER_BIN."
  fi

  log "Launched: $CIA_REPORT_URL"
}

main "$@"
