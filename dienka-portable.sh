#!/data/data/com.termux/files/usr/bin/bash

COMMAND=$1
INSTALL_DIR="$HOME/dienka"

if [ "$COMMAND" == "install" ]; then
    echo "[*] Creating Dienka folder at $INSTALL_DIR..."
    mkdir -p "$INSTALL_DIR"

    echo "[*] Downloading Ubuntu rootfs..."
    wget -O "$INSTALL_DIR/dienka-rootfs.tar.xz" \
    https://cloud-images.ubuntu.com/releases/server/22.04/release/ubuntu-22.04-server-cloudimg-arm64-root.tar.xz

    echo "[*] Extracting rootfs..."
    tar -xpf "$INSTALL_DIR/dienka-rootfs.tar.xz" -C "$INSTALL_DIR" \
        --exclude=dev --exclude=proc --exclude=sys --exclude=var/lib/snapd

    echo "[*] Creating start script..."
    echo '#!/data/data/com.termux/files/usr/bin/bash
proot -0 -r '"$INSTALL_DIR"' /bin/bash' > "$INSTALL_DIR/start-dienka.sh"
    chmod +x "$INSTALL_DIR/start-dienka.sh"

    echo "[*] Creating optional XFCE installer..."
    cat > "$INSTALL_DIR/install-xfce.sh" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
INSTALL_DIR="$HOME/dienka"

if [ ! -d "$INSTALL_DIR" ]; then
    echo "Dienka not found! Run 'dienka-portable install' first."
    exit 1
fi

echo "[*] Updating Ubuntu packages..."
proot -0 -r "$INSTALL_DIR" apt update -y
proot -0 -r "$INSTALL_DIR" apt upgrade -y

echo "[*] Installing XFCE, apps, and utilities..."
proot -0 -r "$INSTALL_DIR" apt install -y \
    xfce4 xfce4-goodies x11-utils xterm dbus-x11 \
    firefox nano htop vim wget curl git

echo "[*] Configuring XFCE desktop theme (green + purple)..."
mkdir -p "$INSTALL_DIR/root/.config/xfce4/xfconf/xfce-perchannel-xml"
cat > "$INSTALL_DIR/root/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" <<XTHEME
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net/ThemeName" type="string" value="Adwaita"/>
  <property name="Net/IconThemeName" type="string" value="Adwaita"/>
  <property name="Gtk/FontName" type="string" value="Monospace 10"/>
</channel>
XTHEME

echo "[*] Creating desktop launchers for Termux..."
cat > "$INSTALL_DIR/root/start-desktop.sh" <<SH
#!/data/data/com.termux/files/usr/bin/bash
export DISPLAY=:1
startxfce4
SH
chmod +x "$INSTALL_DIR/root/start-desktop.sh"

echo "[*] XFCE installation complete!"
echo "Run '$INSTALL_DIR/start-dienka.sh' and then '~/dienka/root/start-desktop.sh' inside Dienka to start XFCE."
chmod +x "$INSTALL_DIR/install-xfce.sh"
EOF

    echo "[*] Installation complete!"
    echo "Run '$INSTALL_DIR/start-dienka.sh' to enter Dienka."
    echo "Optional: run '$INSTALL_DIR/install-xfce.sh' to install XFCE desktop with pre-configured apps and theme."

else
    echo "Usage: $0 install"
fi
