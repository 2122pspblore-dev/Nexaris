#!/usr/bin/env bash
set -Eeuo pipefail

# This script runs as root inside the Archiso image root.
install -Dm755 /root/nexaris-shell /usr/bin/nexaris-shell
cat > /usr/bin/nexaris-start-shell <<'EOF'
#!/usr/bin/env bash
set -Eeuo pipefail
# Keep KWin as compositor/window manager, but replace Plasma's desktop layer.
for _attempt in {1..30}; do
    pgrep -x plasmashell >/dev/null 2>&1 && break
    sleep 1
done
if pgrep -x plasmashell >/dev/null 2>&1; then
    pkill -TERM -x plasmashell || true
    for _attempt in {1..10}; do
        pgrep -x plasmashell >/dev/null 2>&1 || break
        sleep 0.2
    done
fi
exec /usr/bin/nexaris-shell
EOF
chmod 755 /usr/bin/nexaris-start-shell
install -Dm755 /root/nexaris-update /usr/bin/nexaris-update
install -Dm755 /root/nexaris-compat /usr/bin/nexaris-compat
install -Dm644 /root/nexaris-update-check.service /usr/lib/systemd/system/nexaris-update-check.service
install -Dm644 /root/nexaris-update-check.timer /usr/lib/systemd/system/nexaris-update-check.timer

useradd --create-home --groups wheel,audio,video,storage,optical --shell /bin/bash nexaris
passwd --delete nexaris

install -d -m755 /etc/sddm.conf.d
install -d -m755 /usr/share/wayland-sessions
cat > /usr/share/wayland-sessions/nexaris.desktop <<'EOF'
[Desktop Entry]
Name=Nexaris
Comment=Nexaris desktop session using the KWin Wayland compositor
Exec=/usr/bin/startplasma-wayland
TryExec=/usr/bin/startplasma-wayland
Type=Application
DesktopNames=Nexaris;KDE;
EOF
cat > /etc/sddm.conf.d/10-nexaris-live.conf <<'EOF'
[Autologin]
User=nexaris
Session=nexaris
Relogin=false

[General]
DisplayServer=wayland
EOF

install -d -o nexaris -g nexaris -m755 /home/nexaris/.config/autostart
cat > /home/nexaris/.config/autostart/nexaris-shell.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Nexaris Desktop
Comment=Start the Nexaris desktop shell
Exec=/usr/bin/nexaris-start-shell
Terminal=false
X-KDE-autostart-phase=2
EOF
chown nexaris:nexaris /home/nexaris/.config/autostart/nexaris-shell.desktop

systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable power-profiles-daemon.service
systemctl enable sddm.service
systemctl enable nexaris-update-check.timer

rm -f /root/nexaris-shell /root/nexaris-update /root/nexaris-compat /root/nexaris-update-check.service /root/nexaris-update-check.timer
