#!/bin/bash
set -e
Password="mama is the best"

lsblk

read -p "choose the installtion Disk" Disk
read -p "enter username" USERNAME
read -p "enter Region" Region
read -p "enter city" City
read -p "waht do you want to install ?" packages

sgdisk --zap-all $DISK
sgdisk -n 1:0:+512M -t 1:ef00 $Disk
sgdisk -n 2:0:0 -t 2:8300 $Disk

mkfs.fat -F32 ${Disk}p1
mkfs.ext4 -F ${Disk}p2
echo "shit!"

mount ${Disk}p1 /mnt/boot
echo "shit!!"

pacstrap -K /mnt base linux linux-firmware
genfstab -U /mnt >>/mnt/etc/fstab

arch-chroot /mnt /bin/bash <<EOF
ln -sf /usr/share/zoneinfo/$Region/$City /etc/localtime

hwclock --systohc

pacman -S --noconfirm sddm nano sudo

echo $USERNAME >> /etc/hostname
useradd -m -G wheel -s /bin/bash $USERNAME
echo "root:$Password" | chpasswd
echo "$USERNAME:$Password" | chpasswd

pacman -S --noconfirm networkmanager
systemctl enable NetworkManager

sudo pacman -S --noconfirm grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg


systemctl enable sddm

pacman -S --noconfirm $packages
exit

EOF
