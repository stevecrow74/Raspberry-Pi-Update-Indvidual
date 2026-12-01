#!/bin/bash

echo "Updating package lists..."
sudo apt update || exit 1

echo ""
echo "Finding available upgrades..."

mapfile -t packages < <(
    apt list --upgradable 2>/dev/null |
    tail -n +2 |
    cut -d/ -f1
)

total=${#packages[@]}

echo "Found $total packages to upgrade."

count=0

for package in "${packages[@]}"; do
    count=$((count + 1))

    echo ""
    echo "======================================"
    echo "[$count/$total] Upgrading: $package"
    echo "======================================"

    sudo apt install --only-upgrade "$package" -y

    if [ $? -ne 0 ]; then
        echo "WARNING: Failed to upgrade $package"
        echo "Continuing with next package..."
    fi

    echo "Completed: $package"
done

echo ""
echo "======================================"
echo "All individual upgrades completed."
echo "======================================"

sudo apt autoremove -y
sudo apt clean
