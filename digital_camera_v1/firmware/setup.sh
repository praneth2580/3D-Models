#!/bin/bash
# Set up the compact digital camera on a fresh Raspberry Pi OS Lite (Bookworm, 64-bit) on the Pi Zero 2 W.
# Run it once, on the Pi, from this folder:   sudo ./setup.sh
# It installs picamera2 and gpiozero, turns on the power button (gpio-shutdown on GPIO3), copies the app to
# /opt/camera and starts it at every boot. Photos go to ~/DCIM of the user who ran sudo.
set -e
if [ "$(id -u)" != 0 ]; then echo "run with sudo"; exit 1; fi
USER_HOME=$(getent passwd "${SUDO_USER:-pi}" | cut -d: -f6)
CFG=/boot/firmware/config.txt
[ -f "$CFG" ] || CFG=/boot/config.txt

apt-get update
apt-get install -y --no-install-recommends python3-picamera2 python3-gpiozero python3-lgpio

# camera detected automatically (IMX219 and Camera Module 3); power button; Bluetooth off (saves power)
grep -q '^camera_auto_detect=1' "$CFG" || echo 'camera_auto_detect=1' >> "$CFG"
grep -q 'gpio-shutdown' "$CFG" || echo 'dtoverlay=gpio-shutdown,gpio_pin=3,active_low=1,gpio_pull=up' >> "$CFG"
grep -q 'disable-bt' "$CFG" || echo 'dtoverlay=disable-bt' >> "$CFG"
grep -q '^disable_splash=1' "$CFG" || echo 'disable_splash=1' >> "$CFG"

install -d /opt/camera
install -m 755 camera_app.py /opt/camera/camera_app.py
install -d -o "${SUDO_USER:-pi}" "$USER_HOME/DCIM"
sed "s#@DCIM@#$USER_HOME/DCIM#" camera.service > /etc/systemd/system/camera.service
systemctl daemon-reload
systemctl enable camera.service
echo
echo "Done. Edit CAM_WIFI_PASSWORD in /etc/systemd/system/camera.service (8+ characters), then: sudo reboot"
