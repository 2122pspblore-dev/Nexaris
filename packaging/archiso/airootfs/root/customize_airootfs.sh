#!/usr/bin/env bash
set -Eeuo pipefail

# This script runs as root inside the Archiso image root.
install -Dm755 /root/nexaris-shell /usr/bin/nexaris-shell
cat > /etc/nexaris-release <<'EOF'
NAME=Nexaris
ID=nexaris
VERSION_ID=0.2-preview
EOF
install -Dm755 /root/nexaris-start-shell /usr/bin/nexaris-start-shell
install -Dm755 /root/nexaris-update /usr/bin/nexaris-update
install -Dm755 /root/nexaris-compat /usr/bin/nexaris-compat
install -Dm644 /root/nexaris-update-check.service /usr/lib/systemd/system/nexaris-update-check.service
install -Dm644 /root/nexaris-update-check.timer /usr/lib/systemd/system/nexaris-update-check.timer

# Installer assets and launcher. The installer itself runs as root and delegates
# disk selection/partitioning to Archinstall's guided workflow.
install -Dm755 /root/nexaris-installer /usr/bin/nexaris-installer
install -Dm755 /root/nexaris-postinstall.sh /usr/share/nexaris/nexaris-postinstall.sh
install -Dm644 /root/nexaris-archinstall.json /usr/share/nexaris/archinstall.json
install -Dm644 /root/nexaris-installer.desktop /usr/share/applications/nexaris-installer.desktop

useradd --create-home --groups wheel,audio,video,storage,optical --shell /bin/bash nexaris
passwd --delete nexaris

# The live account is temporary and the image is ephemeral. This NOPASSWD rule
# is deliberately added only to the live ISO; Archinstall creates normal
# password-protected users on the installed system.
install -d -m 0750 /etc/sudoers.d
cat > /etc/sudoers.d/10-nexaris-live <<'EOF'
nexaris ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 0440 /etc/sudoers.d/10-nexaris-live
visudo -cf /etc/sudoers.d/10-nexaris-live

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

rm -f /root/nexaris-shell /root/nexaris-start-shell /root/nexaris-update /root/nexaris-compat /root/nexaris-update-check.service /root/nexaris-update-check.timer /root/nexaris-installer /root/nexaris-postinstall.sh /root/nexaris-archinstall.json /root/nexaris-installer.desktop
