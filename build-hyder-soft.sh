#!/bin/bash
# Hyder Soft OS (blind users) - Created by Mustaqeem Hyder
# Debian 13 (trixie) par chalayen:  sudo bash build-hyder-soft.sh
set -e
[ "$(id -u)" -eq 0 ] || { echo "sudo ke saath chalayen"; exit 1; }

apt-get update
apt-get install -y live-build

mkdir -p hyder-soft && cd hyder-soft
lb config \
  --distribution trixie \
  --archive-areas "main contrib non-free-firmware" \
  --debian-installer live \
  --iso-volume "HYDER_SOFT" \
  --iso-publisher "Mustaqeem Hyder" \
  --iso-application "Hyder Soft OS"

mkdir -p config/package-lists config/hooks/normal
I=config/includes.chroot
mkdir -p $I/etc/xdg/autostart $I/etc/dconf/db/local.d $I/etc/dconf/profile $I/etc/lightdm

cat > config/package-lists/hyder.list.chroot <<'LIST'
task-mate-desktop
lightdm
lightdm-gtk-greeter
orca
speech-dispatcher
speech-dispatcher-espeak-ng
espeak-ng
brltty
at-spi2-core
dconf-cli
firefox-esr
libreoffice
vlc
network-manager-gnome
LIST

# Login screen par screen reader
cat > $I/etc/lightdm/lightdm-gtk-greeter.conf <<'CONF'
[greeter]
reader=orca
a11y-states=+reader
CONF

# Desktop par accessibility pehle se on
printf 'user-db:user\nsystem-db:local\n' > $I/etc/dconf/profile/user
cat > $I/etc/dconf/db/local.d/00-hyder <<'CONF'
[org/gnome/desktop/interface]
toolkit-accessibility=true

[org/gnome/desktop/a11y/applications]
screen-reader-enabled=true

[org/mate/interface]
accessibility=true

[org/mate/desktop/applications/at/visual]
exec='orca'
startup=true
CONF

# Bol kar khush aamdeed
cat > $I/etc/xdg/autostart/hyder-welcome.desktop <<'CONF'
[Desktop Entry]
Type=Application
Name=Hyder Soft Welcome
Exec=spd-say -w "Welcome to Hyder Soft. Created by Mustaqeem Hyder."
CONF

echo "Hyder Soft OS - Created by Mustaqeem Hyder" > $I/etc/motd

cat > config/hooks/normal/9000-hyder.hook.chroot <<'HOOK'
#!/bin/sh
set -e
dconf update
sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="Hyder Soft OS - Created by Mustaqeem Hyder"/' /usr/lib/os-release
HOOK
chmod +x config/hooks/normal/9000-hyder.hook.chroot

lb build
echo "Tayyar! ISO file hyder-soft folder mein hai."
