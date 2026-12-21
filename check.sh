echo "========== OS =========="
cat /etc/os-release

echo "========== DESKTOP =========="
echo "$XDG_CURRENT_DESKTOP"
gnome-shell --version

echo "========== SESSION =========="
echo "$XDG_SESSION_TYPE"

echo "========== ARCHITECTURE =========="
uname -m
dpkg --print-architecture

echo "========== SOFTWARE =========="
rofi -version

echo "========== PACKAGES =========="
dpkg-query -W rofi dconf-cli gnome-shell
