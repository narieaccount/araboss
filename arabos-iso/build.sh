#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
WORK=/tmp/arabos-build
P="$WORK/profile"
LOCALREPO=/tmp/arabos-repo

pacman -Syu --noconfirm --needed archiso git base-devel sudo

useradd -m builder || true
echo "builder ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/builder
mkdir -p /tmp/aur "$LOCALREPO"
chown builder:builder /tmp/aur

sudo -u builder git clone --depth 1 https://aur.archlinux.org/yay-bin.git /tmp/aur/yay-bin
(cd /tmp/aur/yay-bin && sudo -u builder makepkg -si --noconfirm)
sudo -u builder yay -S --noconfirm --needed --answerdiff None --answerclean None calamares
find /home/builder/.cache/yay -name '*.pkg.tar.zst' ! -name '*-debug-*' -exec cp {} "$LOCALREPO/" \;
repo-add "$LOCALREPO/arabos.db.tar.gz" "$LOCALREPO"/*.pkg.tar.zst

rm -rf "$WORK"
mkdir -p "$WORK"
cp -r /usr/share/archiso/configs/releng "$P"

find "$P/airootfs/etc/systemd" \( -name '*networkd*' -o -name 'iwd.service' -o -name 'cloud-*' \) -exec rm -rf {} +
rm -rf "$P/airootfs/etc/systemd/network" "$P/airootfs/etc/systemd/system/getty@tty1.service.d"

cp -r "$REPO/profile/airootfs/." "$P/airootfs/"

cat "$P/packages.x86_64" "$REPO/profile/packages.txt" \
  | sed 's/#.*//; s/[[:space:]]*$//' | sed '/^$/d' \
  | grep -vxE 'virtualbox-guest-utils-nox|cloud-init|iwd' \
  | sort -u > "$WORK/packages.tmp"
mv "$WORK/packages.tmp" "$P/packages.x86_64"

cat >> "$P/pacman.conf" <<EOF

[arabos]
SigLevel = Optional TrustAll
Server = file://$LOCALREPO
EOF

S="$P/airootfs/etc/systemd/system"
mkdir -p "$S/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/sddm.service "$S/display-manager.service"
ln -sf /usr/lib/systemd/system/graphical.target "$S/default.target"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$S/multi-user.target.wants/NetworkManager.service"
ln -sf /etc/systemd/system/arabos-live.service "$S/multi-user.target.wants/arabos-live.service"

sed -i \
  -e 's/^iso_name=.*/iso_name="arabos"/' \
  -e 's/^iso_label=.*/iso_label="ARABOS_V1"/' \
  -e 's/^iso_publisher=.*/iso_publisher="ArabOS"/' \
  -e 's/^iso_application=.*/iso_application="ArabOS v1 Live"/' \
  "$P/profiledef.sh"

cat >> "$P/profiledef.sh" <<'EOF'
file_permissions+=(
  ["/usr/bin/arabos-os-release"]="0:0:755"
  ["/usr/bin/arabos-live-setup"]="0:0:755"
  ["/usr/bin/arabos-welcome"]="0:0:755"
  ["/usr/bin/arabos-appearance"]="0:0:755"
  ["/usr/bin/arabos-grub-tidy"]="0:0:755"
  ["/etc/sudoers.d/live"]="0:0:440"
)
EOF

grep -rlI 'Arch Linux install medium' "$P/grub" "$P/efiboot" "$P/syslinux" 2>/dev/null \
  | xargs -r sed -i 's/Arch Linux install medium/ArabOS v1/g'

mkdir -p "$REPO/out"
mkarchiso -v -w "$WORK/work" -o "$REPO/out" "$P"
ls -lh "$REPO/out"
