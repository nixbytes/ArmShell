#!/bin/bash

# Configuration
SOURCE_FILE="asmsh.s"
OBJ_FILE="armshell.o"
BIN_FILE="armshell"
TEMP_DIR="./.qemu_temp"

# Colors for script output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Starting ArmShell Build & Test Cycle...${NC}"

# --- Toolchain Detection ---
if command -v arm-linux-gnueabi-as >/dev/null 2>&1; then
    AS="arm-linux-gnueabi-as"
    LD="arm-linux-gnueabi-ld"
elif command -v arm-none-eabi-as >/dev/null 2>&1; then
    AS="arm-none-eabi-as"
    LD="arm-none-eabi-ld"
else
    echo -e "${RED}❌ Error: ARM Toolchain not found.${NC}"
    echo -e "Please install it using: brew install arm-none-eabi-gcc"
    exit 1
fi

echo -e "🛠 Using toolchain: ${GREEN}$AS${NC}"

# 1. Create temp directory
mkdir -p $TEMP_DIR

# 2. Assemble
echo -n "🔨 Assembling... "
if $AS -o $TEMP_DIR/$OBJ_FILE $SOURCE_FILE; then
    echo -e "${GREEN}Done${NC}"
else
    echo -e "${RED}Failed${NC}"
    exit 1
fi

# 3. Link
echo -n "🔗 Linking... "
if $LD -o $TEMP_DIR/$BIN_FILE $TEMP_DIR/$OBJ_FILE; then
    echo -e "${GREEN}Done${NC}"
else
    echo -e "${RED}Failed${NC}"
    exit 1
fi

# 4. Run in QEMU
if command -v qemu-arm >/dev/null 2>&1; then
    echo -e "\n${GREEN}🐚 Launching ArmShell in QEMU User-Mode...${NC}"
    echo -e "--------------------------------------------------"
    qemu-arm $TEMP_DIR/$BIN_FILE
    echo -e "--------------------------------------------------"
    echo -e "\n${GREEN}✅ Execution Finished.${NC}"
elif command -v qemu-system-arm >/dev/null 2>&1; then
    echo -e "\n${RED}❌ Error: Found 'qemu-system-arm' but NOT 'qemu-arm'.${NC}"
    echo -e "${YELLOW}Explanation:${NC}"
    echo -e "You have the SYSTEM emulator installed, but this project requires the USER emulator."
    echo -e "- 'qemu-system-arm' is for booting full operating systems."
    echo -e "- 'qemu-arm' is for running single binaries (what we need)."
    echo -e "\nTry running: ${GREEN}brew reinstall qemu${NC}"
    exit 1
else
    echo -e "\n${RED}❌ Error: QEMU not found.${NC}"
    echo -e "Install it via: ${GREEN}brew install qemu${NC}"
    exit 1
fi
