# Compile Variscite bootloader (Kernel 5.15.71) with falcon mode (fast boot without U-boot)
# Use Ubuntu 22.04

# 1. Install packages in Ubuntu
sudo apt install -y flex bison pkg-config libncurses-dev libyaml-dev libssl-dev

# 2. Download scripts and patches
git clone https://github.com/jsjsjs000/imx8mp_variscite_falcon_mode.git
# cd ~/imx8mp_variscite_falcon_mode/
chmod +x imx8mp_variscite_falcon_mode/scripts/*.sh

mkdir ~/imx8mp-var-dart-bootloader/
# cp -r imx8mp_variscite_falcon_mode/{scripts,patches} ~/imx8mp-var-dart-bootloader/
# chmod +x scripts/*.sh

cd ~/imx8mp-var-dart-bootloader/


# 3. Download i.MX 8M plus bootloader packages
../imx8mp_variscite_falcon_mode/scripts/1-download_and_build_bootloader.sh
# Accept license - press: q, q, y, Enter

# ??????????????????????????
# list available SD cards
lsblk -e7
#> /dev/mmcblk0 or /dev/sda or /dev/sdb or ...
# sd_card=/dev/mmcblk0
# sd_card=/dev/sda
# sd_card=/dev/sdb
sd_card=/dev/sdc      # jarsulk home PC




# 4. Kernel standalone (a) of Kernel from Yocto (b)
# (Kernel standalone don't have modules)

# 4.a. Kernel standalone
# Download Linux Kernel. Or use Linux BSD in Yocto - Phytec PD23.1.0
../imx8mp_variscite_falcon_mode/scripts/2-optional_download_linux_kernel.sh
../imx8mp_variscite_falcon_mode/scripts/3-optional_apply_linux_kernel_patch.sh

# Compile normal U-boot with SPL command and write to SD card
# Set variables: toolchain_source, toolchain_sysroot in script '/scripts/4-compile_and_write_to_sd_card.sh'
../imx8mp_variscite_falcon_mode/scripts/4-compile_and_write_to_sd_card.sh kernel normal ${sd_card}

../imx8mp_variscite_falcon_mode/scripts/6-unmount_sd_card.sh
# remove SD card and run i.MX devboard

# Apply falcon patches, compile bootloader and write to SD card
../imx8mp_variscite_falcon_mode/scripts/5-apply_falcon_patches.sh
../imx8mp_variscite_falcon_mode/scripts/4-compile_and_write_to_sd_card.sh kernel falcon ${sd_card}

../imx8mp_variscite_falcon_mode/scripts/6-unmount_sd_card.sh
# remove SD card and run i.MX devboard




# fix bug version `GLIBC_2.38' not found
# ./mkimage_imx8: /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.38' not found (required by ./mkimage_imx8)
sudo apt install build-essential zlib1g-dev
cd ~/imx8mp-var-dart-bootloader/imx-boot-tools/imx-mkimage/iMX8M
rm -f mkimage_imx8
