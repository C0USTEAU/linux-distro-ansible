#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname -- "$0")" && pwd)"
sudo pacman -S --needed archlinux-keyring
sudo pacman -Syu
sudo pacman -S --needed ansible git python-pip base-devel wayland-protocols wlroots0.20 gvim bat networkmanager tree
sudo mkdir -p /etc/ansible
sudo cp "$SCRIPT_DIR/hosts" /etc/ansible/hosts
ansible-galaxy collection install kewlfft.aur
