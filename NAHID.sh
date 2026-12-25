#!/usr/bin/env bash
# ============================================================
#        NAHID TCP BOT — PROTECTED BUILD LAUNCHER
#        Source encrypted — readable .py / .html নেই
#        Telegram : https://t.me/nahidh4cks
# ============================================================
#  bash NAHID.sh              → ইনস্টল (প্রথমবার) + রান
#  bash NAHID.sh --reinstall  → আবার প্যাকেজ ইনস্টল
# ============================================================

cd "$(dirname "${BASH_SOURCE[0]:-$0}")" || exit 1
ROOT="$(pwd)"
LOG="$ROOT/setup_log.txt"
MARK="$ROOT/.nahid_installed"
TG_LINK="https://t.me/nahidh4cks"
YT_LINK="https://youtube.com/@nahidh4cksisback"
PORT_SHOW="${PORT:-8000}"

RESET=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
RED=$'\033[91m'; GREEN=$'\033[92m'; YELLOW=$'\033[93m'; BLUE=$'\033[94m'
CYAN=$'\033[96m'; PINK=$'\033[38;5;206m'
RGB=( $'\033[38;5;196m' $'\033[38;5;208m' $'\033[38;5;226m' $'\033[38;5;118m'
      $'\033[38;5;51m'  $'\033[38;5;45m'  $'\033[38;5;93m'  $'\033[38;5;201m' )
RGB_LEN=${#RGB[@]}

IS_TERMUX=0
[ -n "$TERMUX_VERSION" ] || [ -d /data/data/com.termux ] && IS_TERMUX=1
: > "$LOG"

LOGO=(
"███╗   ██╗ █████╗ ██╗  ██╗██╗██████╗ "
"████╗  ██║██╔══██╗██║  ██║██║██╔══██╗"
"██╔██╗ ██║███████║███████║██║██║  ██║"
"██║╚██╗██║██╔══██║██╔══██║██║██║  ██║"
"██║ ╚████║██║  ██║██║  ██║██║██████╔╝"
"╚═╝  ╚═══╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚═════╝ "
)

banner() {
    clear 2>/dev/null
    local i=0 off=$(( RANDOM % RGB_LEN ))
    echo ""
    for line in "${LOGO[@]}"; do
        printf '  %s%s%s%s\n' "${RGB[$(( (i + off) % RGB_LEN ))]}" "$BOLD" "$line" "$RESET"
        i=$(( i + 1 ))
    done
    printf '  %s%s    ⚡  PROTECTED  TCP  BOT  PANEL  ⚡%s\n' "$YELLOW" "$BOLD" "$RESET"
    printf '  %s%s  ──────────────────────────────────────%s\n' "$PINK" "$BOLD" "$RESET"
    printf '  %s%s  Telegram : %s%s\n' "$CYAN" "$BOLD" "$TG_LINK" "$RESET"
    printf '  %s%s  YouTube  : %s%s\n' "$CYAN" "$BOLD" "$YT_LINK" "$RESET"
    printf '  %s%s  ──────────────────────────────────────%s\n\n' "$PINK" "$BOLD" "$RESET"
}

bar() {
    local w=30 f=$(( $1 * 30 / $2 )) i out=""
    for (( i=0; i<w; i++ )); do
        if (( i < f )); then out+="${RGB[$(( (i + $1) % RGB_LEN ))]}█"; else out+="${DIM}░"; fi
    done
    printf '%s%s' "$out" "$RESET"
}

ok()   { printf '  %s%s[✔]%s %s\n' "$GREEN" "$BOLD" "$RESET" "$*"; }
warn() { printf '  %s%s[!]%s %s\n' "$YELLOW" "$BOLD" "$RESET" "$*"; }
err()  { printf '  %s%s[✗]%s %s\n' "$RED" "$BOLD" "$RESET" "$*"; }
step() { printf '\n  %s%s[*] %s%s\n' "$CYAN" "$BOLD" "$*" "$RESET"; }

FORCE=0
[ "$1" = "--reinstall" ] && FORCE=1
banner

for f in run.py _nahid_data.py requirements.txt; do
    if [ ! -f "$f" ]; then
        err "ফাইল পাওয়া যায়নি: $f"
        exit 1
    fi
done
ok "Protected build — সোর্স কোড এনক্রিপ্টেড"

install_all() {
    if [ "$IS_TERMUX" -eq 1 ]; then
        step "স্টোরেজ পারমিশন..."
        if [ ! -d "$HOME/storage/shared" ]; then
            warn "Allow চাপুন"
            termux-setup-storage; sleep 4
        else
            ok "স্টোরেজ OK"
        fi
        step "প্যাকেজ আপডেট..."
        export DEBIAN_FRONTEND=noninteractive
        pkg update -y -o Dpkg::Options::="--force-confold" >>"$LOG" 2>&1 || true
        pkg upgrade -y -o Dpkg::Options::="--force-confold" >>"$LOG" 2>&1 || true
        step "সিস্টেম প্যাকেজ..."
        for p in python clang make pkg-config libffi openssl binutils; do
            printf '  %s⏳ %s%s ' "$YELLOW" "$p" "$RESET"
            if pkg install -y "$p" >>"$LOG" 2>&1; then printf '%s✅%s\n' "$GREEN" "$RESET"
            else printf '%s❌%s\n' "$RED" "$RESET"; fi
        done
    fi

    step "পাইথন চেক..."
    command -v python3 >/dev/null 2>&1 || { err "python3 নেই"; exit 1; }
    ok "$(python3 --version 2>&1)"
    PY=python3

    step "পাইথন মডিউল ইনস্টল..."
    export MATHLIB=m
    export AIOHTTP_NO_EXTENSIONS=1 MULTIDICT_NO_EXTENSIONS=1
    export YARL_NO_EXTENSIONS=1 FROZENLIST_NO_EXTENSIONS=1
    export PIP_DISABLE_PIP_VERSION_CHECK=1

    mapfile -t REQS < <(grep -vE '^\s*(#|$)' requirements.txt | tr -d '\r')
    TOTAL=${#REQS[@]}; DONE=0; FAILED=()
    for spec in "${REQS[@]}"; do
        DONE=$(( DONE + 1 ))
        name="${spec%%[<>=!~ ]*}"
        printf '  %s⏳ %-22s [%d/%d]%s' "$YELLOW" "$name" "$DONE" "$TOTAL" "$RESET"
        if $PY -m pip install --prefer-binary -q "$spec" >>"$LOG" 2>&1 \
           || $PY -m pip install --prefer-binary -q --break-system-packages "$spec" >>"$LOG" 2>&1 \
           || $PY -m pip install -q --no-cache-dir "$spec" >>"$LOG" 2>&1; then
            printf '\r\033[2K  %s✅ %-22s সফল%s\n' "$GREEN" "$name" "$RESET"
        else
            printf '\r\033[2K  %s❌ %-22s ব্যর্থ%s\n' "$RED" "$name" "$RESET"
            FAILED+=("$spec")
        fi
        printf '     '; bar "$DONE" "$TOTAL"; printf '  %d%%\n' $(( DONE * 100 / TOTAL ))
    done

    step "যাচাই..."
    $PY - <<'PYEOF'
import importlib, sys
mods = ["httpx","aiohttp","requests","Crypto.Cipher.AES","google.protobuf",
        "protobuf_decoder.protobuf_decoder","google_play_scraper","psutil","jwt","pytz","cfonts"]
bad=[]
for m in mods:
    try:
        importlib.import_module(m); print(f"  \033[92m✅ {m}\033[0m")
    except Exception as e:
        print(f"  \033[91m❌ {m}: {e}\033[0m"); bad.append(m)
sys.exit(1 if bad else 0)
PYEOF
    if [ $? -eq 0 ]; then
        ok "সব মডিউল OK"
        date > "$MARK"
    else
        warn "কিছু মডিউল ফেল — bash NAHID.sh --reinstall"
        exit 1
    fi
}

if [ "$FORCE" -eq 1 ] || [ ! -f "$MARK" ]; then
    install_all
else
    ok "আগেই ইনস্টল আছে — সরাসরি চালু"
fi

command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock 2>/dev/null

echo ""
printf '  %s%s🚀 Protected panel চালু হচ্ছে...%s\n' "$GREEN" "$BOLD" "$RESET"
printf '  %s%s🌐 http://127.0.0.1:%s%s\n' "$CYAN" "$BOLD" "$PORT_SHOW" "$RESET"
printf '  %s%s⛔ CTRL+C দিয়ে বন্ধ%s\n\n' "$DIM" "$BOLD" "$RESET"
sleep 1
exec python3 run.py
