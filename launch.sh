#!/bin/zsh

echo "Reloading Hyprland..."
hyprctl reload

echo "Restarting Quickshell..."
pkill quickshell
quickshell -p ~/Dev/dotfile/quickshell/shell.qml &

echo "Restarting SwayNC..."
swaync-client -rs

echo "All done!"
