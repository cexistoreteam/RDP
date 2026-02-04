#!/bin/bash

# --- [ CEXI RDP MANAGER V3.0 - ULTIMATE EDITION ] ---
# Features: Auto-Install Dev Tools, Google Drive, Full Version List
# Optimized for: DigitalOcean Premium AMD (KVM)

R='\033[1;31m'; G='\033[1;32m'; Y='\033[1;33m'; B='\033[1;34m'
M='\033[1;35m'; C='\033[1;36m'; W='\033[1;37m'; NC='\033[0m'

DETECTED_IP=$(echo $SSH_CLIENT | awk '{print $1}')
MY_SERVER_IP=$(curl -s ifconfig.me)

# --- [ 1. SYSTEM CHECK & PREP ] ---
prepare_system() {
    clear
    echo -e "${C}[*] Checking System Dependencies...${NC}"
    
    # Install Docker if missing
    if ! command -v docker &> /dev/null; then
        echo -e "${Y}[!] Docker not found. Installing...${NC}"
        curl -fsSL https://get.docker.com | sh
        echo -e "${G}[✓] Docker Installed.${NC}"
    fi

    # Install Fail2Ban for security
    if ! command -v fail2ban-client &> /dev/null; then
        sudo apt update -q && sudo apt install -y fail2ban > /dev/null 2>&1
    fi
}

show_header() {
    clear
    echo -e "${M}"
    echo '    ██████╗ ██████╗ ██████╗     ██╗   ██╗██████╗ '
    echo '    ██╔══██╗██╔══██╗██╔══██╗    ██║   ██║╚════██╗'
    echo '    ██████╔╝██║  ██║██████╔╝    ██║   ██║ █████╔╝'
    echo '    ██╔══██╗██║  ██║██╔═══╝     ╚██╗ ██╔╝██╔═══╝ '
    echo '    ██║  ██║██████╔╝██║          ╚████╔╝ ███████╗'
    echo '    ╚═╝  ╚═╝╚═════╝ ╚═╝           ╚═══╝  ╚══════╝'
    echo -e "    ${W}V3.0: DEV & BACKUP EDITION (MOBILE FRIENDLY)${NC}"
    echo -e "${B}--------------------------------------------------${NC}"
}

# --- [ MAIN LOGIC ] ---
prepare_system
show_header

echo -e "${W}[1] Deploy Windows (Auto-Install Tools)${NC}"
echo -e "${W}[2] Delete Windows (Reset)${NC}"
echo -e "${W}[3] Monitor Logs${NC}"
echo -e "${B}--------------------------------------------------${NC}"
echo -ne "${Y}Pilihan: ${NC}"; read opt

case $opt in
    1)
        # --- SELECT VERSION ---
        echo -e "\n${Y}SILA PILIH WINDOWS (Gunakan kod 'Value'):${NC}"
        echo -e " Value  | Version                   | Size"
        echo -e "${B}--------------------------------------${NC}"
        echo -e " ${G}win11${NC}  | Windows 11 Pro             | 5.4 GB"
        echo -e " ${G}win10${NC}  | Windows 10 Pro (Recommended)| 5.7 GB"
        echo -e " ${G}tiny11${NC} | Tiny 11 (Ringan/Laju)      | 3.0 GB"
        echo -e " ${G}ltsc10${NC} | Windows 10 LTSC            | 4.6 GB"
        echo -e " ${G}2022${NC}   | Windows Server 2022        | 4.7 GB"
        echo -e " ${G}2019${NC}   | Windows Server 2019        | 5.3 GB"
        echo -e " ${G}2016${NC}   | Windows Server 2016        | 6.5 GB"
        echo -e "${B}--------------------------------------${NC}"
        
        echo -ne "${W}Masukkan Value (cth: win10): ${NC}"; read WIN_VER
        
        # --- CREDENTIALS ---
        echo -ne "${W}Set Username: ${NC}"; read WIN_USER
        echo -ne "${W}Set Password: ${NC}"; read -s WIN_PASS; echo
        
        # --- HARDWARE ---
        echo -e "\n${M}[!] Hardware Setup (DO Premium AMD)${NC}"
        echo -ne "${W}RAM (cth 12G): ${NC}"; read RAM
        echo -ne "${W}Cores (cth 6): ${NC}"; read CORES
        echo -ne "${W}Disk (cth 64G): ${NC}"; read DISK

        # --- PORTS ---
        echo -e "\n${M}[!] Port Setup (Guna 25000 ke atas)${NC}"
        echo -ne "${Y}Port Web (cth 25000): ${NC}"; read P_WEB
        echo -ne "${Y}Port RDP (cth 25001): ${NC}"; read P_RDP
        
        # --- FIREWALL ---
        echo -ne "${C}[*] Configuring Firewall... ${NC}"
        sudo ufw allow 22/tcp > /dev/null 2>&1
        sudo ufw allow $P_WEB/tcp > /dev/null 2>&1
        sudo ufw allow $P_RDP/tcp > /dev/null 2>&1
        sudo ufw allow $P_RDP/udp > /dev/null 2>&1
        echo "y" | sudo ufw enable > /dev/null 2>&1
        echo -e "${G}DONE${NC}"

        # --- KVM CHECK ---
        echo -e "${W}[*] Checking Virtualization...${NC}"
        docker rm -f windows > /dev/null 2>&1
        
        if [ -e /dev/kvm ]; then
            echo -e "${G}🔥 KVM DIKESAN! Mode Laju.${NC}"
            DEVICE_FLAG="--device /dev/kvm"
        else
            echo -e "${R}⚠️ KVM TIADA. Mode Software.${NC}"
            DEVICE_FLAG=""
        fi

        echo -e "${W}[*] Deploying Windows & Installing Tools...${NC}"
        echo -e "${M}Auto-Install List:${NC} Chrome, Google Drive, Git, Python, Node.js, Flutter"
        echo -e "${Y}(Amaran: Installation tools bermula selepas Windows hidup. Tunggu 5-10 minit.)${NC}"
        
        # --- DEPLOYMENT ---
        docker run -d \
          --name windows \
          --cap-add NET_ADMIN \
          --privileged \
          $DEVICE_FLAG \
          -p $P_WEB:8006 \
          -p $P_RDP:3389 \
          -p $P_RDP:3389/udp \
          -e VERSION="$WIN_VER" \
          -e USERNAME="$WIN_USER" \
          -e PASSWORD="$WIN_PASS" \
          -e RAM_SIZE="$RAM" \
          -e CPU_CORES="$CORES" \
          -e DISK_SIZE="$DISK" \
          -e INSTALL="googlechrome,googledrive,git,python,nodejs,flutter" \
          --restart always \
          dockurr/windows

        echo -e "\n${G}✅ SIAP!${NC}"
        echo -e "Web Monitor : http://$MY_SERVER_IP:$P_WEB"
        echo -e "RDP Address : $MY_SERVER_IP:$P_RDP"
        echo -e "${Y}Nota: Login Google Drive manually dalam Windows untuk Auto Backup.${NC}"
        echo -e "${Y}Nota: 'Antigravity Google' boleh dibuka melalui Chrome.${NC}"
        ;;
    2)
        docker rm -f windows
        echo -e "${G}Windows Deleted.${NC}"
        ;;
    3) docker logs -f windows ;;
    *) exit 0 ;;
esac