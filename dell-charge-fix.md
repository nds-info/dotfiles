# Dell charge bloquée sous Linux
## Symptôme
Batterie affiche "pending-charge" ou "Not charging" même branchée sur secteur, même quand la batterie est sous le seuil de démarrage.
## Cause
Le mode conservation Dell (seuils 75-80%) est activé et buggue sous Linux en bloquant la charge.
## Vérifier les seuils actifs
```bash
cat /sys/class/power_supply/BAT0/charge_control_start_threshold
cat /sys/class/power_supply/BAT0/charge_control_end_threshold
```
## Corriger (désactiver les seuils)
```bash
echo 0 | sudo tee /sys/class/power_supply/BAT0/charge_control_start_threshold
echo 0 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold
```
## Rendre permanent (au boot)
Créer un service systemd :
```bash
sudo tee /etc/systemd/system/dell-charge-fix.service > /dev/null <<'EOF'
[Unit]
Description=Disable Dell charge thresholds
After=multi-user.target
[Service]
Type=oneshot
ExecStart=/bin/sh -c 'echo 0 > /sys/class/power_supply/BAT0/charge_control_start_threshold; echo 0 > /sys/class/power_supply/BAT0/charge_control_end_threshold'
RemainAfterExit=yes
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl enable dell-charge-fix.service
```
## Alternative : seuils personnalisés
Exemple pour charger entre 50% et 80% :
```bash
echo 50 | sudo tee /sys/class/power_supply/BAT0/charge_control_start_threshold
echo 80 | sudo tee /sys/class/power_supply/BAT0/charge_control_end_threshold
```
