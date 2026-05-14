#!/usr/bin/env bash
set -euo pipefail

# ==========================================
# Dotfiles installer
# ==========================================
# Installs and links a curated macOS dev environment:
# Xcode CLT, Homebrew + Brewfile, oh-my-zsh + plugins,
# Powerlevel10k, NVM, iTerm2 profile, and dotfile symlinks.

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ------------------------------------------
# Output helpers
# ------------------------------------------
readonly C_RESET=$'\033[0m'
readonly C_BLUE=$'\033[1;34m'
readonly C_GREEN=$'\033[1;32m'
readonly C_YELLOW=$'\033[1;33m'
readonly C_RED=$'\033[1;31m'

info()    { printf "%s>>%s %s\n" "$C_BLUE"   "$C_RESET" "$*"; }
success() { printf "%sOK%s %s\n" "$C_GREEN"  "$C_RESET" "$*"; }
warn()    { printf "%s!!%s %s\n" "$C_YELLOW" "$C_RESET" "$*"; }
error()   { printf "%sXX%s %s\n" "$C_RED"    "$C_RESET" "$*" >&2; }

# ------------------------------------------
# Status tracking
# ------------------------------------------
declare -a STATUS_INSTALLED=()
declare -a STATUS_SKIPPED=()
declare -a STATUS_MANUAL=()

mark_installed() { STATUS_INSTALLED+=("$1"); }
mark_skipped()   { STATUS_SKIPPED+=("$1"); }
mark_manual()    { STATUS_MANUAL+=("$1"); }

# ------------------------------------------
# preflight
# ------------------------------------------
preflight() {
  info "Preflight checks..."
  if [ "$(uname)" != "Darwin" ]; then
    error "This installer only supports macOS (Darwin). Detected: $(uname)"
    exit 1
  fi
  local arch
  arch="$(uname -m)"
  if [ "$arch" != "arm64" ]; then
    warn "Non-arm64 architecture detected ($arch). Homebrew prefix may differ from /opt/homebrew."
  fi
  success "Running on $(uname) $arch"
}

# ------------------------------------------
# Xcode Command Line Tools
# ------------------------------------------
install_xcode_clt() {
  if xcode-select -p &>/dev/null; then
    success "Xcode CLT already installed"
    mark_skipped "Xcode Command Line Tools"
  else
    info "Installing Xcode Command Line Tools..."
    xcode-select --install || true
    info "Waiting for Xcode CLT installation to complete..."
    until xcode-select -p &>/dev/null; do sleep 5; done
    success "Xcode CLT installed"
    mark_installed "Xcode Command Line Tools"
  fi
}

# ------------------------------------------
# Homebrew + Brewfile
# ------------------------------------------
install_homebrew() {
  if command -v brew &>/dev/null; then
    success "Homebrew already installed"
    mark_skipped "Homebrew"
  else
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    mark_installed "Homebrew"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"
  info "Running brew bundle..."
  brew bundle --file="$DOTFILES/Brewfile" --no-lock
  success "Homebrew packages installed"
  mark_installed "Brewfile packages"
}

# ------------------------------------------
# oh-my-zsh
# ------------------------------------------
install_omz() {
  if [ -d "$HOME/.oh-my-zsh" ]; then
    success "oh-my-zsh already installed"
    mark_skipped "oh-my-zsh"
  else
    info "Installing oh-my-zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    success "oh-my-zsh installed"
    mark_installed "oh-my-zsh"
  fi
}

# ------------------------------------------
# oh-my-zsh plugins
# ------------------------------------------
install_omz_plugins() {
  local custom_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
  local plugins_dir="$custom_dir/plugins"
  mkdir -p "$plugins_dir"

  clone_plugin() {
    local repo="$1" dest_name="$2"
    local dest="$plugins_dir/$dest_name"
    if [ -d "$dest" ]; then
      success "Plugin already installed: $dest_name"
      mark_skipped "zsh plugin: $dest_name"
    else
      info "Installing zsh plugin: $dest_name"
      git clone --depth=1 "https://github.com/$repo.git" "$dest"
      mark_installed "zsh plugin: $dest_name"
    fi
  }

  clone_plugin "zsh-users/zsh-autosuggestions"      "zsh-autosuggestions"
  clone_plugin "zsh-users/zsh-syntax-highlighting"  "zsh-syntax-highlighting"
  clone_plugin "MichaelAquilina/zsh-you-should-use" "you-should-use"
}

# ------------------------------------------
# Powerlevel10k theme
# ------------------------------------------
install_p10k() {
  local p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
  if [ -d "$p10k_dir" ]; then
    success "Powerlevel10k already installed"
    mark_skipped "Powerlevel10k"
  else
    info "Installing Powerlevel10k..."
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
    success "Powerlevel10k installed"
    mark_installed "Powerlevel10k"
  fi
}

# ------------------------------------------
# NVM
# ------------------------------------------
install_nvm() {
  if [ -d "$HOME/.nvm" ]; then
    success "NVM already installed"
    mark_skipped "NVM"
  else
    info "Installing NVM..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    success "NVM installed"
    mark_installed "NVM"
  fi
}

# ------------------------------------------
# Symlink dotfiles
# ------------------------------------------
link_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    success "Already linked: $dest"
    return
  fi
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    local backup
    backup="${dest}.backup-$(date +%Y%m%d)"
    warn "Backing up existing $dest → $backup"
    mv "$dest" "$backup"
  fi
  ln -sfn "$src" "$dest"
  success "Linked: $dest → $src"
}

symlink_dotfiles() {
  info "Linking dotfiles..."
  link_file "$DOTFILES/zsh/.zshrc"    "$HOME/.zshrc"
  link_file "$DOTFILES/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
  link_file "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"
  link_file "$DOTFILES/nvim"          "$HOME/.config/nvim"
  mark_installed "dotfile symlinks"
}

# ------------------------------------------
# iTerm2 profile
# ------------------------------------------
import_iterm_profile() {
  if [ -f "$DOTFILES/iterm/Sparta.json" ]; then
    info "Opening iTerm2 profile for import..."
    if open -a iTerm2 "$DOTFILES/iterm/Sparta.json" 2>/dev/null; then
      mark_installed "iTerm2 profile opened"
    else
      warn "iTerm2 not found — install it first, then open iterm/Sparta.json manually"
      mark_manual "iTerm2 profile (open iterm/Sparta.json once iTerm2 is installed)"
    fi
    warn "Manual step: in iTerm2, go to Preferences → Profiles and set 'Sparta' as default"
    mark_manual "Set 'Sparta' as default profile in iTerm2 → Preferences → Profiles"
  else
    warn "No iTerm2 profile found at iterm/Sparta.json"
    mark_skipped "iTerm2 profile (missing file)"
  fi
}

# ------------------------------------------
# Final summary
# ------------------------------------------
print_summary() {
  printf "\n"
  printf "%s========== Install summary ==========%s\n" "$C_BLUE" "$C_RESET"

  if [ "${#STATUS_INSTALLED[@]}" -gt 0 ]; then
    printf "\n%sInstalled / applied:%s\n" "$C_GREEN" "$C_RESET"
    for item in "${STATUS_INSTALLED[@]}"; do
      printf "  [+] %s\n" "$item"
    done
  fi

  if [ "${#STATUS_SKIPPED[@]}" -gt 0 ]; then
    printf "\n%sSkipped (already present):%s\n" "$C_YELLOW" "$C_RESET"
    for item in "${STATUS_SKIPPED[@]}"; do
      printf "  [=] %s\n" "$item"
    done
  fi

  if [ "${#STATUS_MANUAL[@]}" -gt 0 ]; then
    printf "\n%sNeeds manual action:%s\n" "$C_RED" "$C_RESET"
    for item in "${STATUS_MANUAL[@]}"; do
      printf "  [!] %s\n" "$item"
    done
  fi

  printf "\n%sNext steps:%s\n" "$C_BLUE" "$C_RESET"
  printf "  1. Open iTerm2 and set the 'Sparta' profile as default\n"
  printf "  2. Run: nvm install --lts\n"
  printf "  3. (optional) Run: p10k configure\n"
  printf "  4. exec zsh — to reload the shell\n"
  printf "\n"
}

# ------------------------------------------
# Entrypoint
# ------------------------------------------
main() {
  preflight
  install_xcode_clt
  install_homebrew
  install_omz
  install_omz_plugins
  install_p10k
  install_nvm
  symlink_dotfiles
  import_iterm_profile
  print_summary
}

# Only run main if executed directly (not sourced).
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
  main "$@"
fi
