#!/bin/bash
# Script d'optimisation batterie Dell XPS Ubuntu
# Usage : sudo ./optim_battery.sh

echo "🔥 Optimisation batterie Dell XPS en cours..."

# 1️⃣ Activer TLP
echo "✅ Activation TLP..."
sudo systemctl enable tlp
sudo systemctl start tlp

# 2️⃣ Détecter source d'alimentation
POWER_SRC=$(cat /sys/class/power_supply/AC/online 2>/dev/null)
if [ "$POWER_SRC" == "1" ]; then
    echo "🔌 Mode AC détecté : économie CPU limitée"
else
    echo "🔋 Mode batterie détecté : appliquer tous les réglages"
    
    # 3️⃣ CPU en mode powersave
    echo "⚡ CPU : powersave"
    sudo cpufreq-set -g powersave

    # 4️⃣ Powertop auto-tune
    echo "🔧 Powertop : auto-tune"
    sudo powertop --auto-tune

    # 5️⃣ Luminosité à 60%
    echo "💡 Luminosité écran à 60%"
    MAX_BRIGHT=$(cat /sys/class/backlight/intel_backlight/max_brightness)
    NEW_BRIGHT=$((MAX_BRIGHT*60/100))
    sudo tee /sys/class/backlight/intel_backlight/brightness <<< "$NEW_BRIGHT"

    # 6️⃣ Désactiver Bluetooth
    echo "📴 Désactivation Bluetooth"
    sudo systemctl stop bluetooth

    # 7️⃣ USB auto-suspend
    echo "🔌 USB autosuspend activé"
    echo 'auto' | sudo tee /sys/bus/usb/devices/*/power/control 2>/dev/null
fi

echo "✅ Optimisation terminée ! Profite de ton XPS 🔋"
