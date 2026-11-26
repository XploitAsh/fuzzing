#!/usr/bin/env bash

# ==============================================================================
# Script Name   : install_tools.sh
# Description   : Automated Installer for Advanced Fuzzing Tooling
#                 - uff (Unleashed ffuf - by sw33tLie)
#                 - kiterunner (API endpoint discovery - by Assetnote)
# Target Dirs   : /usr/local/bin and /usr/bin
# Author        : XploitAsh (https://github.com/XploitAsh)
# Repository    : https://github.com/XploitAsh/fuzzing
# ==============================================================================

set -eo pipefail

# ANSI Colors
RED="\033[0;31m"
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
BLUE="\033[0;34m"
CYAN="\033[0;36m"
BOLD="\033[1m"
NC="\033[0m"

log_info() {
    echo -e "${BLUE}[*]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[+]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

log_error() {
    echo -e "${RED}[-]${NC} $1"
}

print_banner() {
    echo -e "${CYAN}${BOLD}"
    cat << "EOF"
  ______               _               _______           _     
 |  ____|             (_)             |__   __|         | |    
 | |__ _   _ ________  _ _ __   __ _     | | ___   ___  | |___ 
 |  __| | | |_  /_  / | | '_ \ / _` |    | |/ _ \ / _ \ | / __|
 | |  | |_| |/ / / /  | | | | | (_| |    | | (_) | (_) || \__ \
 |_|   \__,_/___/___| |_|_| |_|\__, |    |_|\___/ \___/ |_|___/
                                __/ |                          
                               |___/                           
EOF
    echo -e "${NC} Automated Setup: ${BOLD}uff (Unleashed ffuf)${NC} & ${BOLD}kiterunner (kr)${NC}"
    echo -e " Target Destination: /usr/local/bin and /usr/bin"
    echo -e " Author: XploitAsh | Repo: https://github.com/XploitAsh/fuzzing\n"
}

# Determine Privilege Escalation
check_privileges() {
    if [[ $EUID -eq 0 ]]; then
        SUDO_CMD=""
    else
        if command -v sudo &>/dev/null; then
            SUDO_CMD="sudo"
        else
            log_error "Root privileges or sudo required to install into /usr/local/bin and /usr/bin."
            exit 1
        fi
    fi
}

# Ensure base packages
check_base_deps() {
    log_info "Verifying base system dependencies..."
    local missing=()
    for dep in curl wget tar git; do
        if ! command -v "$dep" &>/dev/null; then
            missing+=("$dep")
        fi
    done

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_info "Installing missing dependencies: ${missing[*]}..."
        if command -v apt-get &>/dev/null; then
            $SUDO_CMD apt-get update -y && $SUDO_CMD apt-get install -y "${missing[@]}"
        elif command -v yum &>/dev/null; then
            $SUDO_CMD yum install -y "${missing[@]}"
        elif command -v pacman &>/dev/null; then
            $SUDO_CMD pacman -Sy --noconfirm "${missing[@]}"
        else
            log_warn "Package manager not recognized. Please install: ${missing[*]}"
        fi
    fi
}

# Ensure Go compiler is installed (required for uff)
ensure_golang() {
    log_info "Checking Golang installation..."
    local install_go=false

    if command -v go &>/dev/null; then
        local go_version
        go_version=$(go version | awk '{print $3}' | sed 's/go//')
        local major minor
        major=$(echo "$go_version" | cut -d. -f1)
        minor=$(echo "$go_version" | cut -d. -f2)

        if [[ "$major" -lt 1 ]] || [[ "$major" -eq 1 && "$minor" -lt 21 ]]; then
            log_warn "Detected older Go version ($go_version). Go 1.21+ is recommended for uff."
            install_go=true
        else
            log_success "Compatible Go version detected: go$go_version"
        fi
    else
        log_warn "Go compiler not found."
        install_go=true
    fi

    if [[ "$install_go" = true ]]; then
        log_info "Downloading and installing official Golang 1.23.0..."
        local arch="amd64"
        if [[ "$(uname -m)" =~ (aarch64|arm64) ]]; then
            arch="arm64"
        fi

        local go_tarball="go1.23.0.linux-${arch}.tar.gz"
        local go_url="https://go.dev/dl/${go_tarball}"

        local tmp_dir
        tmp_dir=$(mktemp -d)
        wget -q --show-progress -O "$tmp_dir/$go_tarball" "$go_url"
        
        $SUDO_CMD rm -rf /usr/local/go
        $SUDO_CMD tar -C /usr/local -xzf "$tmp_dir/$go_tarball"
        rm -rf "$tmp_dir"

        export PATH="/usr/local/go/bin:$PATH"
        if ! grep -q '/usr/local/go/bin' /etc/profile 2>/dev/null; then
            echo 'export PATH=/usr/local/go/bin:$PATH' | $SUDO_CMD tee -a /etc/profile >/dev/null
        fi

        log_success "Golang installed at /usr/local/go: $(go version)"
    fi

    # Ensure GOPATH environment is set
    export GOPATH="${GOPATH:-$HOME/go}"
    export PATH="$PATH:$GOPATH/bin"
}

# Install uff (Unleashed ffuf)
install_uff() {
    log_info "Installing uff (Unleashed ffuf - sw33tLie/uff)..."
    log_info "Executing: go install github.com/sw33tLie/uff/v2@latest"

    go install github.com/sw33tLie/uff/v2@latest

    local gopath_bin
    gopath_bin="$(go env GOPATH)/bin"
    local uff_src="$gopath_bin/uff"

    if [[ ! -f "$uff_src" ]]; then
        # Check standard fallback
        if [[ -f "$HOME/go/bin/uff" ]]; then
            uff_src="$HOME/go/bin/uff"
        fi
    fi

    if [[ -f "$uff_src" ]]; then
        log_info "Deploying uff binary to system paths..."
        $SUDO_CMD cp -f "$uff_src" /usr/local/bin/uff
        $SUDO_CMD chmod +x /usr/local/bin/uff

        # Symlink / mirror to /usr/bin for universal availability
        $SUDO_CMD cp -f "$uff_src" /usr/bin/uff 2>/dev/null || true
        $SUDO_CMD chmod +x /usr/bin/uff 2>/dev/null || true

        log_success "uff successfully installed to /usr/local/bin/uff and /usr/bin/uff"
    else
        log_error "Failed to locate compiled uff binary at $uff_src"
        exit 1
    fi
}

# Install Kiterunner (kr)
install_kiterunner() {
    log_info "Installing Kiterunner (kr - Assetnote)..."
    local kr_version="v1.0.2"
    local arch="amd64"

    if [[ "$(uname -m)" =~ (aarch64|arm64) ]]; then
        log_warn "Kiterunner official prebuilt is x86_64/amd64. Attempting AMD64 package."
    fi

    local tarball="kiterunner_1.0.2_linux_amd64.tar.gz"
    local download_url="https://github.com/assetnote/kiterunner/releases/download/${kr_version}/${tarball}"

    local tmp_dir
    tmp_dir=$(mktemp -d)
    log_info "Downloading Kiterunner archive..."
    wget -q --show-progress -O "$tmp_dir/$tarball" "$download_url"

    log_info "Extracting Kiterunner binary..."
    tar -xzf "$tmp_dir/$tarball" -C "$tmp_dir"

    if [[ -f "$tmp_dir/kr" ]]; then
        log_info "Deploying kr binary to system paths..."
        $SUDO_CMD cp -f "$tmp_dir/kr" /usr/local/bin/kr
        $SUDO_CMD chmod +x /usr/local/bin/kr

        # Mirror to /usr/bin
        $SUDO_CMD cp -f "$tmp_dir/kr" /usr/bin/kr 2>/dev/null || true
        $SUDO_CMD chmod +x /usr/bin/kr 2>/dev/null || true

        log_success "kiterunner (kr) installed to /usr/local/bin/kr and /usr/bin/kr"
    else
        log_error "Could not find 'kr' binary in extracted archive."
        rm -rf "$tmp_dir"
        exit 1
    fi

    # Clean up archive immediately
    log_info "Cleaning up temporary archives and tar files..."
    rm -rf "$tmp_dir"
    log_success "Cleaned up Kiterunner tarball archive."
}

# Ensure all repo scripts are executable
auto_chmod_scripts() {
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    log_info "Setting execution permissions (+x) on all scripts in $script_dir..."
    find "$script_dir" -type f -name "*.sh" -exec chmod +x {} +
    log_success "Execution permissions updated."
}

# Verify installed tools
verify_installation() {
    echo -e "\n${GREEN}${BOLD}======================================================${NC}"
    echo -e "${GREEN}${BOLD}             Installation Verification                ${NC}"
    echo -e "${GREEN}${BOLD}======================================================${NC}"

    if command -v uff &>/dev/null; then
        echo -e "${GREEN}[✓] uff binary:${NC} $(which uff)"
        uff -V 2>/dev/null || uff -h 2>&1 | head -n 2 || true
    else
        echo -e "${RED}[✗] uff binary not found in PATH${NC}"
    fi

    echo ""
    if command -v kr &>/dev/null; then
        echo -e "${GREEN}[✓] kr (kiterunner) binary:${NC} $(which kr)"
        kr version 2>/dev/null || kr --help 2>&1 | head -n 3 || true
    else
        echo -e "${RED}[✗] kr binary not found in PATH${NC}"
    fi
    echo -e "${GREEN}${BOLD}======================================================${NC}\n"
}

main() {
    print_banner
    check_privileges
    check_base_deps
    ensure_golang
    install_uff
    install_kiterunner
    auto_chmod_scripts
    verify_installation

    log_success "Setup complete! Both 'uff' and 'kr' are ready for system-wide execution."
}

main "$@"
