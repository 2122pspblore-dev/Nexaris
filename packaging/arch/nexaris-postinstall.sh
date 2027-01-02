#!/usr/bin/env bash
set -Eeuo pipefail

ASSETS=/run/nexaris-installer
[[ -s "$ASSETS/nexaris-shell" ]]
[[ -s "$ASSETS/nexaris-start-shell" ]]

install -Dm755 "$ASSETS/nexaris-shell" /usr/bin/nexaris-shell
install -Dm755 "$ASSETS/nexaris-start-shell" /usr/bin/nexaris-start-shell

cat > /etc/nexaris-release <<'EOF'
NAME=Nexaris
ID=nexaris
VERSION_ID=0.3.0
EOF

install -d -m 0755 /usr/share/wayland-sessions /etc/xdg/autostart /etc/sddm.conf.d
cat > /usr/share/wayland-sessions/nexaris.desktop <<'EOF'
[Desktop Entry]
Name=Nexaris
Comment=Nexaris desktop using the KWin Wayland compositor
Exec=/usr/bin/startplasma-wayland
TryExec=/usr/bin/startplasma-wayland
Type=Application
DesktopNames=Nexaris;KDE;
EOF

cat > /etc/xdg/autostart/nexaris-shell.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Nexaris Desktop
Comment=Start the Nexaris desktop shell
Exec=/usr/bin/nexaris-start-shell
Terminal=false
X-KDE-autostart-phase=2
EOF

cat > /etc/sddm.conf.d/10-nexaris.conf <<'EOF'
[General]
DisplayServer=wayland
EOF

systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable power-profiles-daemon.service
systemctl enable sddm.service

echo "Nexaris desktop setup completed."
