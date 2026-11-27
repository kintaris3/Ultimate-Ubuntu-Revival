#!/usr/bin/env bash

# Colors for terminal readability
BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_banner() {
    clear
    cat << "BANNER_EOF"
 _   _ _ _   _                 _       
| | | | | |_(_)_ __ ___   __ _| |_ ___ 
| | | | | __| | '_ ` _ \ / _` | __/ _ \
| |_| | | |_| | | | | | | (_| | ||  __/
 \___/|_|\__|_|_| |_| |_|\__,_|\__\___|
  _   _ _                 _         ____            _            _ 
 | | | | |__  _   _ _ __ | |_ _   _|  _ \ _____   _(_)_   ____ _| |
 | | | | '_ \| | | | '_ \| __| | | | |_) / _ \ \ / / \ \ / / _` | |
 | |_| | |_) | |_| | | | | |_| |_| |  _ <  __/\ V /| |\ V / (_| | |
  \___/|_.__/ \__,_|_| |_|\__|\__,_|_| \_\___| \_/ |_| \_/ \__,_|_|
                                                                   
        /\_/\
       ( o.o )   "Old hardware isn't dead—let's wake it up!"
        > ^ <

        Code written by Christopher G. Pitts Jr.
        More Ultimate Ubuntu tools: https://github.com/kintaris3
BANNER_EOF
    echo ""
}

pause_prompt() {
    echo ""
    read -p "Press Enter to return to the Revival Menu..."
}

# Hardware detection helpers
detect_system_type() {
    if ls /sys/class/power_supply/BAT* &>/dev/null || [ -d /proc/acpi/button/lid ]; then
        IS_LAPTOP=1
    else
        IS_LAPTOP=0
    fi

    PRODUCT_NAME=$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null || echo "Unknown")
    if echo "$PRODUCT_NAME" | grep -iqE "MacBook|MacPro|Macmini|iMac"; then
        IS_MAC=1
    else
        IS_MAC=0
    fi
}

# --- MODULE 1: MEMORY & SWAP BOOST (ZRAM) ---
boost_memory() {
    echo -e "\n${BOLD}${CYAN}=== [1] Memory & Swap Boost (ZRAM + Kernel Tuning) ===${NC}"
    echo "ZRAM creates a compressed swap space directly inside your RAM. On older"
    echo "systems with 4GB-8GB RAM, this prevents freezes when browser tabs fill up"
    echo "memory—without wearing out your SSD or slowing down on a hard drive."
    echo ""
    sudo -v

    echo -e "${CYAN}--> Installing & configuring zram-tools (zstd compression, 50% RAM)...${NC}"
    sudo apt update && sudo apt install -y zram-tools

    cat << 'EOF' | sudo tee /etc/default/zramswap > /dev/null
ALGO=zstd
PERCENT=50
PRIORITY=100
EOF

    echo -e "${CYAN}--> Applying responsive memory & cache pressure sysctl tweaks...${NC}"
    cat << 'EOF' | sudo tee /etc/sysctl.d/99-ubuntu-revival.conf > /dev/null
vm.swappiness=100
vm.vfs_cache_pressure=50
EOF

    sudo sysctl --system > /dev/null
    sudo systemctl restart zramswap 2>/dev/null || true

    echo -e "${GREEN}Memory & ZRAM optimization complete!${NC}"
}

# --- MODULE 2: THERMAL, BATTERY & MACBOOK / LAPTOP TUNING ---
tune_thermals_wifi() {
    detect_system_type
    echo -e "\n${BOLD}${CYAN}=== [2] Thermal, Battery & Wi-Fi Power-Save Tuning ===${NC}"
    echo -e "Detected Chassis: ${YELLOW}${PRODUCT_NAME}${NC}"
    echo ""
    sudo -v

    echo -e "${CYAN}--> Installing thermal management & sensor tools (thermald, lm-sensors)...${NC}"
    sudo apt update && sudo apt install -y thermald lm-sensors
    sudo systemctl enable --now thermald 2>/dev/null || true

    if [ "$IS_LAPTOP" -eq 1 ]; then
        echo -e "${CYAN}--> Laptop detected! Installing TLP battery & power optimizer...${NC}"
        sudo apt install -y tlp tlp-rdw
        sudo systemctl enable --now tlp
    fi

    if [ "$IS_MAC" -eq 1 ]; then
        echo -e "\n${YELLOW}Apple Mac hardware detected ($PRODUCT_NAME)!${NC}"
        read -p "Install & enable 'mbpfan' for smooth MacBook/Mac thermal fan curves? [Y/n]: " INC_MBPFAN
        if [[ "${INC_MBPFAN:-Y}" =~ ^[Yy]$ ]]; then
            sudo apt install -y mbpfan
            sudo systemctl enable --now mbpfan
            echo -e "${GREEN}mbpfan enabled!${NC}"
        fi
    fi

    echo ""
    echo -e "${YELLOW}Wi-Fi Stability Fix:${NC} Ubuntu's default Wi-Fi power-saving mode often causes"
    echo "slow speeds or random disconnects on older Intel and Broadcom laptop cards."
    read -p "Disable Wi-Fi power saving (sets wifi.powersave = 2)? [Y/n]: " FIX_WIFI
    if [[ "${FIX_WIFI:-Y}" =~ ^[Yy]$ ]]; then
        sudo mkdir -p /etc/NetworkManager/conf.d
        echo -e "[connection]\nwifi.powersave = 2" | sudo tee /etc/NetworkManager/conf.d/default-wifi-powersave-on.conf > /dev/null
        sudo systemctl restart NetworkManager
        echo -e "${GREEN}Wi-Fi power saving disabled for maximum stability!${NC}"
    fi

    echo -e "\n${GREEN}Thermal & power tuning complete!${NC}"
}

# --- MODULE 3: SSD LONGEVITY & STORAGE RESPONSIVENESS ---
optimize_storage() {
    echo -e "\n${BOLD}${CYAN}=== [3] SSD Longevity & Storage Responsiveness ===${NC}"
    echo "Enables weekly SSD TRIM so solid-state drives stay fast over time,"
    echo "and checks drive types to reduce unnecessary background disk writes."
    echo ""
    sudo -v

    echo -e "${CYAN}--> Enabling weekly fstrim.timer for SSD health & speed...${NC}"
    sudo systemctl enable --now fstrim.timer
    sudo fstrim -av 2>/dev/null || true

    RAM_GB=$(free -g | awk '/^Mem:/{print $2}')
    if [ "$RAM_GB" -ge 7 ]; then
        echo ""
        echo -e "${YELLOW}RAM Temp Folder Option:${NC} You have ${RAM_GB}GB RAM. Mounting /tmp in RAM (tmpfs)"
        echo "speeds up temporary file extraction and cuts unnecessary SSD wear."
        read -p "Mount /tmp in RAM via /etc/fstab? [y/N]: " TMP_RAM
        if [[ "$TMP_RAM" =~ ^[Yy]$ ]]; then
            if ! grep -q "^tmpfs /tmp tmpfs" /etc/fstab; then
                echo "tmpfs /tmp tmpfs defaults,noatime,nosuid,nodev,mode=1777,size=2G 0 0" | sudo tee -a /etc/fstab > /dev/null
                echo -e "${GREEN}/tmp RAM mount added (takes effect on next reboot).${NC}"
            else
                echo -e "${GREEN}/tmp is already configured in /etc/fstab.${NC}"
            fi
        fi
    fi

    echo -e "\n${GREEN}Storage optimization complete!${NC}"
}

# --- MODULE 4: DESKTOP SNAPPINESS & LEGACY VIDEO ACCELERATION ---
desktop_snappiness() {
    echo -e "\n${BOLD}${CYAN}=== [4] Desktop Snappiness & Legacy Media Toggles ===${NC}"
    echo "Older integrated GPUs (like Intel HD 4000 or older Radeon/NVIDIA chips) can"
    echo "feel sluggish with heavy desktop animations or software video decoding."
    echo ""

    # Toggle 1: GNOME Animations
    echo -e "${YELLOW}[Option A] Disable Desktop Window Animations:${NC}"
    echo "Makes windows, menus, and workspaces snap open instantaneously without"
    echo "taxing older integrated graphics."
    read -p "Disable GNOME animations for instant window response? [Y/n]: " T_ANIM
    if [[ "${T_ANIM:-Y}" =~ ^[Yy]$ ]]; then
        gsettings set org.gnome.desktop.interface enable-animations false 2>/dev/null || true
        echo -e "${GREEN}Desktop animations disabled!${NC}\n"
    fi

    # Toggle 2: Legacy Hardware Video Acceleration (VA-API)
    echo -e "${YELLOW}[Option B] Legacy Hardware Video Decoding (VA-API Drivers):${NC}"
    echo "Installs Intel (i965 / intel-media) and Mesa VA-API drivers so HD video"
    echo "playback in browsers and media players uses your GPU instead of pegging"
    echo "an older CPU at 100%."
    read -p "Install legacy & modern VA-API video acceleration drivers? [Y/n]: " T_VAAPI
    if [[ "${T_VAAPI:-Y}" =~ ^[Yy]$ ]]; then
        sudo -v
        sudo apt update && sudo apt install -y i965-va-driver intel-media-va-driver mesa-va-drivers vainfo
        echo -e "${GREEN}Hardware video acceleration drivers installed!${NC}\n"
    fi

    # Toggle 3: Trim Background Indexers & Crash Reporters
    echo -e "${YELLOW}[Option C] Trim Heavy Background Indexers & Crash Reporters:${NC}"
    echo "Disables Ubuntu's background crash-reporting daemon (apport) and pauses"
    echo "heavy background file indexing to save RAM and idle CPU cycles."
    read -p "Trim background crash & indexing services? [Y/n]: " T_BG
    if [[ "${T_BG:-Y}" =~ ^[Yy]$ ]]; then
        sudo -v
        sudo systemctl disable --now apport.service 2>/dev/null || true
        systemctl --user mask tracker-miner-fs-3.service localsearch-3.service 2>/dev/null || true
        echo -e "${GREEN}Background resource trim applied!${NC}"
    fi
}

# --- MODULE 5: HARDWARE & BOTTLENECK INSPECTOR ---
hardware_inspector() {
    detect_system_type
    echo -e "\n${BOLD}${CYAN}=== [5] Hardware & Bottleneck Inspector ===${NC}"

    echo -e "\n${YELLOW}--- Machine & CPU ---${NC}"
    echo "Model: $PRODUCT_NAME"
    lscpu | grep -E "Model name|CPU\(s\):" | sed 's/^[ \t]*//'

    echo -e "\n${YELLOW}--- Memory & ZRAM Swap Status ---${NC}"
    free -h
    if command -v zramctl &> /dev/null && [ -n "$(zramctl)" ]; then
        echo ""
        zramctl
    fi

    echo -e "\n${YELLOW}--- Storage Drives (ROTA: 0 = SSD, 1 = Spinning HDD) ---${NC}"
    lsblk -d -o NAME,MODEL,SIZE,ROTA

    if [ "$IS_LAPTOP" -eq 1 ] && command -v upower &> /dev/null; then
        BAT_PATH=$(upower -e | grep -i battery | head -n 1)
        if [ -n "$BAT_PATH" ]; then
            echo -e "\n${YELLOW}--- Laptop Battery Health ---${NC}"
            upower -i "$BAT_PATH" | grep -E "state:|percentage:|capacity:|energy-full:" | sed 's/^[ \t]*//'
        fi
    fi

    if command -v sensors &> /dev/null; then
        echo -e "\n${YELLOW}--- Current Temperatures ---${NC}"
        sensors 2>/dev/null | grep -E "Package id 0:|Core 0:|Core 1:|temp1:" | head -n 6
    fi
}

# --- MAIN MENU LOOP ---
while true; do
    print_banner
    echo -e "${BOLD}${CYAN}Select an Ultimate Ubuntu Revival Module:${NC}"
    echo "  1) Memory & Swap Boost (ZRAM Compression + Kernel Tuning)"
    echo "  2) Thermal, Battery & MacBook/Laptop Wi-Fi Tuning"
    echo "  3) SSD Longevity & Storage Responsiveness (TRIM + Optional RAM /tmp)"
    echo "  4) Desktop Snappiness & Legacy Video Acceleration Toggles"
    echo "  5) Hardware & Bottleneck Diagnostic Inspector"
    echo "  6) Full One-Click Revival (Runs Modules 1-4 Automatically)"
    echo "  7) Exit"
    echo ""
    read -p "Enter your choice [1-7]: " CHOICE

    case $CHOICE in
        1) boost_memory; pause_prompt ;;
        2) tune_thermals_wifi; pause_prompt ;;
        3) optimize_storage; pause_prompt ;;
        4) desktop_snappiness; pause_prompt ;;
        5) hardware_inspector; pause_prompt ;;
        6)
            boost_memory
            tune_thermals_wifi
            optimize_storage
            desktop_snappiness
            echo -e "\n${GREEN}${BOLD}=== Full System Revival Complete! A reboot is recommended. ===${NC}"
            pause_prompt
            ;;
        7)
            echo "Exiting Ultimate Ubuntu Revival. Enjoy the speed boost!"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid option. Please enter 1-7.${NC}"
            sleep 1
            ;;
    esac
done
