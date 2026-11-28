#!/bin/bash

# --- Color Definitions ---
RED="\033[1;31m"
PINK="\033[1;35m"
CYAN="\033[1;36m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
RESET="\033[0m"

# --- 1. The White Recon Banner ---
show_banner() {
    clear
    echo -e "${PINK}"
    cat << "EOF"
██╗    ██╗██╗  ██╗██╗████████╗███████╗    ██████╗ ███████╗ ██████╗  ██████╗ ███╗   ██╗
██║    ██║██║  ██║██║╚══██╔══╝██╔════╝    ██╔══██╗██╔════╝██╔════╝ ██╔═══██╗████╗  ██║
██║ █╗ ██║███████║██║   ██║   █████╗      ██████╔╝█████╗  ██║      ██║   ██║██╔██╗ ██║
██║███╗██║██╔══██║██║   ██║   ██╔══╝      ██╔══██╗██╔══╝  ██║      ██║   ██║██║╚██╗██║
╚███╔███╔╝██║  ██║██║   ██║   ███████╗    ██║  ██║███████╗╚██████╗ ╚██████╔╝██║ ╚████║
 ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝    ╚═╝  ╚═╝╚══════╝ ╚═════╝  ╚═════╝ ╚═╝  ╚═══╝
EOF
    echo -e "${CYAN}"
    echo "                      /\_/\ "
    echo "                     ( o.o )   <-- cyber spider (Fixed & Faster)"
    echo "                      > ^ < "
    echo -e "${GREEN}"
    echo "      WhiteRecon - Advanced Web Application Reconnaissance Tool"
    echo -e "${YELLOW}"
    echo "      Author: velladurai | github.com/whitenight-i"
    echo -e "${RESET}"
    echo "--------------------------------------------------------------------------------"
}

# --- 2. Tool Auto-Installer ---
install_dependencies() {
    echo -e "${BLUE}[*] Checking for Latest Tool Versions...${RESET}"
    export PATH=$PATH:$(go env GOPATH)/bin
    declare -A tools
    tools=(
        ["amass"]="github.com/owasp-amass/amass/v4/...@latest"
        ["subfinder"]="github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
        ["assetfinder"]="github.com/tomnomnom/assetfinder@latest"
        ["anew"]="github.com/tomnomnom/anew@latest"
        ["httpx"]="github.com/projectdiscovery/httpx/cmd/httpx@latest"
        ["katana"]="github.com/projectdiscovery/katana/cmd/katana@latest"
        ["waybackurls"]="github.com/tomnomnom/waybackurls@latest"
        ["mantra"]="github.com/Brosck/mantra@latest"
    )
    for tool in "${!tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            echo -e "${CYAN}[+] Installing $tool (@latest)...${RESET}"
            [ "$tool" == "katana" ] && CGO_ENABLED=1 go install ${tools[$tool]} || go install -v ${tools[$tool]}
        else
            echo -e "${GREEN}[✔] $tool is present.${RESET}"
        fi
    done
}

# --- 3. Execution Logic ---
show_banner
install_dependencies

echo -e "\n${BLUE}[?] Input Target${RESET}"
read -p "Domain: " TARGET
[[ -z "$TARGET" ]] && exit 1

BASE_DIR="$HOME/$TARGET"
mkdir -p "$BASE_DIR"/{Js,Secreturls,Paramurls,Ifvulnerable}

echo -e "\n${PINK}--- Phase 1: Subdomain Enumeration ---${RESET}"
amass enum -passive -d "$TARGET" -o "$BASE_DIR/amass.txt"
subfinder -d "$TARGET" -o "$BASE_DIR/subfinder.txt"
assetfinder --subs-only "$TARGET" | anew "$BASE_DIR/assetfinder.txt"
cat "$BASE_DIR/amass.txt" "$BASE_DIR/subfinder.txt" "$BASE_DIR/assetfinder.txt" | anew "$BASE_DIR/all_subdomains.txt"

echo -e "\n${PINK}--- Phase 2: High-Speed Live Probing ---${RESET}"
cat "$BASE_DIR/all_subdomains.txt" | httpx -threads 100 -status-code -title -tech-detect -follow-redirects -o "$BASE_DIR/live_fullinfo.txt"
cat "$BASE_DIR/live_fullinfo.txt" | cut -d' ' -f1 | anew "$BASE_DIR/live_subdomains.txt"

echo -e "\n${PINK}--- Phase 3: Turbo Crawling & URL Gathering ---${RESET}"

# FIX: Changed -l to -list for Katana
echo -e "${CYAN}[*] Running Katana with high concurrency...${RESET}"
katana -list "$BASE_DIR/live_subdomains.txt" \
    -c 50 -p 20 -depth 3 \
    -js-crawl -kf all \
    -o "$BASE_DIR/katana.txt"

# WAYBACKURLS Multi-processing
echo -e "${CYAN}[*] Running Waybackurls with multi-processing...${RESET}"
cat "$BASE_DIR/live_subdomains.txt" | waybackurls | anew "$BASE_DIR/wayback.txt"

echo -e "\n${PINK}--- Phase 4: JS Analysis & Secret Hunting ---${RESET}"
cat "$BASE_DIR/katana.txt" "$BASE_DIR/wayback.txt" | grep -E "\.(js|json)$" | anew "$BASE_DIR/Js/javascript.txt"

if [ -s "$BASE_DIR/Js/javascript.txt" ]; then
    echo -e "${CYAN}[*] Searching JS for secrets via Mantra...${RESET}"
    cat "$BASE_DIR/Js/javascript.txt" | mantra -d | grep "+" | anew "$BASE_DIR/Js/mantra.txt"
fi

cat "$BASE_DIR/katana.txt" "$BASE_DIR/wayback.txt" | grep "?" | anew "$BASE_DIR/Paramurls/params.txt"

echo -e "\n${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${YELLOW}WHITE RECON TURBO FINISHED. RESULTS IN: ${BLUE}$BASE_DIR${RESET}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
