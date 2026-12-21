#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Dry-run mode: ./deploy.sh --dry-run  or  DRY_RUN=1 ./deploy.sh
DRY_RUN=${DRY_RUN:-0}
if [ "${1:-}" = "--dry-run" ]; then
  DRY_RUN=1
fi

if [ "$DRY_RUN" -eq 1 ]; then
  echo -e "${YELLOW}Dry-run mode: commands are only printed, nothing is executed.${NC}"
fi

# Run a command quietly; show its output only on failure
run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo -e "${YELLOW}[dry-run] $*${NC}"
    return 0
  fi
  local output status
  output=$("$@" 2>&1)
  status=$?
  if [ $status -ne 0 ]; then
    [ -n "$output" ] && echo "$output"
    echo -e "${RED}✘ $* (exit code $status)${NC}"
  fi
  return $status
}

# Remove existing files and folders to avoid conflicts
run_cmd rm -rf ~/.bashrc ~/.bash_profile ~/.config/{cava,fish,hypr,kitty}

# Define list of folders to skip
skip_folders=("bin" "dunst" "etc" "ncmpcpp" "oomox" "waybar" "wofi" "wpaperd" "zenbu")

# Get current directory
current_dir=$(pwd)

# Check if all skipped folders exist in the current directory
missing=()
for folder in "${skip_folders[@]}"; do
  if [ ! -d "$current_dir/$folder" ]; then
    missing+=("$folder")
  fi
done
if [ ${#missing[@]} -gt 0 ]; then
  echo -e "${RED}✘ Missing folders: ${missing[*]}${NC}"
  exit 1
fi

# Create symbolic links for all directories except skipped ones
failures=()
deployed=()
for item in "$current_dir"/*/; do
  if [ -d "$item" ] && [[ ! " ${skip_folders[*]} " =~ " $(basename "$item") " ]]; then
    target=$(basename "$item")
    if run_cmd stow -R "$target"; then
      [ "$DRY_RUN" -eq 0 ] && deployed+=("$target")
    else
      failures+=("$target")
    fi
  fi
done

if [ "$DRY_RUN" -eq 1 ]; then
  echo -e "${YELLOW}[dry-run] No changes were made. Remove --dry-run to apply.${NC}"
elif [ ${#failures[@]} -eq 0 ]; then
  echo -e "${GREEN}✔ Stowed: ${deployed[*]}${NC}"
else
  echo -e "${RED}✘ Failed: ${failures[*]}${NC}"
  exit 1
fi
