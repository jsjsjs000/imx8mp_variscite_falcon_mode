#!/bin/bash

# -------------------- Set variables --------------------
toolchain_source=/opt/fslc-xwayland/4.0/environment-setup-armv8a-fslc-linux
toolchain_sysroot=/opt/fslc-xwayland/4.0/sysroots/armv8a-fslc-linux

yocto_dir=~/var-fsl-yocto
yocto_source='setup-environment build_xwayland'
# yocto_kernel_dir=${yocto_dir}/build/tmp/work/phyboard_pollux_imx8mp_3-phytec-linux/linux-imx/5.15.71-r0.0/linux-imx-5.15.71/arch/arm64/boot  # tested for devtool modify -x linux-imx linux-imx
# yocto_kernel=${yocto_kernel_dir}/Image

kernel_dir=~/imx8mp-var-dart-linux

ddr_firmware=firmware-imx-8.18
device_tree_sdcard=imx8mp-variscite-dart-pco-sko-falcon-sdcard
device_tree_emmc=imx8mp-variscite-dart-pco-sko-falcon-emmc

# ----------------------------------------
# lsblk -e7  # list SD cards
# sdcard=/dev/mmcblk0  # PCO laptop internal SD card reader
# sdcard=/dev/sda      # PCO laptop external SD card reader
# sdcard=/dev/sdc      # jarsulk home PC

# ----------------------------------------
default="\e[0m"
red="\e[31m"
yellow="\e[33m"
kernel_yocto=$1
normal_falcon=$2
sdcard=$3



function help_and_exit
{
	echo "usage:"
	echo "./scripts/4-compile_and_write_to_sd_card.sh [kernel|yocto] [normal|falcon] sd_card_device"
	echo "  sd_card_device - /dev/mmcblk0 or /dev/sdx"
	echo "  type           - 'lsblk -e7' to list SD card devices"
	exit
}

if [ "$#" -ne 3 ]; then help_and_exit; fi
if [[ "${kernel_yocto}" != "kernel" && "${kernel_yocto}" != "yocto" ]]; then help_and_exit; fi
if [[ "${normal_falcon}" != "normal" && "${normal_falcon}" != "falcon" ]]; then help_and_exit; fi

if [ ! -f "${toolchain_source}" ]; then
	echo -e "${red}Error: BSP toolchain not exists:\n${toolchain_source}\nSet toolchain_source variable.${default}"
	exit 1
fi
if [ ! -d "${toolchain_sysroot}" ]; then
	echo -e "${red}Error: BSP toolchain folder not exists:\n${toolchain_sysroot}\nSet toolchain_sysroot variable.${default}"
	exit 1
fi

if [[ "${kernel_yocto}" == "yocto" && (! -d "${yocto_dir}") ]]; then
	echo -e "${red}Error: Folder '${yocto_dir}' not found.${default}"
	exit 1
fi
if [[ "${kernel_yocto}" == "yocto" && (! -f "${yocto_dir}/${yocto_source}") ]]; then
	echo -e "${red}Error: File '${yocto_dir}/${yocto_source}' not found.${default}"
	exit 1
fi

if [ ! -d "${firmware}/" ]; then
	echo -e "${red}Error: Folder '${firmware}/' not found.${default}"
	exit 1
fi
if [ ! -d "imx-boot-tools/imx-atf/" ]; then
	echo -e "${red}Error: Folder 'imx-boot-tools/imx-atf/' not found.${default}"
	exit 1
fi
if [ ! -d "imx-boot-tools/imx-mkimage/" ]; then
	echo -e "${red}Error: Folder 'imx-boot-tools/imx-mkimage/' not found.${default}"
	exit 1
fi
if [ ! -d "uboot-imx/" ]; then
	echo -e "${red}Error: Folder 'uboot-imx/' not found.${default}"
	exit 1
fi

if [[ "${kernel_yocto}" == "kernel" && ! -d "${kernel_dir}/" ]]; then
	echo -e "${red}Error: Folder '${kernel_dir}/' not found.${default}"
	exit 1
fi
if [[ "${kernel_yocto}" == "yocto" && ! -f ${yocto_kernel} ]]; then
	echo -e "${red}Error: File '${yocto_kernel}' not exists.${default}"
	exit 1
fi

if [ -z "${USER}" ]; then
	echo -e "${red}Error: Variable 'USER' not defined in script.${default}"
	exit 1
fi

if grep "${sdcard}" /etc/mtab > /dev/null 2>&1; then
	echo -n ""
else
	lsblk -e7
	echo -e "\n${red}Error: SD card '${sdcard}' not found in devices.${default}"
	exit 1
fi

clear
echo -e "${yellow}USER = $USER"
echo -e "sdcard = $sdcard"
echo -e "toolchain source = ${toolchain_source}"
echo -e "toolchain sysroot = ${toolchain_sysroot}"
echo -e "${default}"
lsblk -e7
echo

sleep 2



# ---------------------- standard rebuild bootloader

# Variscite SDK toolchain
source ${toolchain_source}
set sysroot ${toolchain_sysroot}

# Build U-Boot
make -j$(nproc) || {
  echo -e "${red}Error: Compile uboot-imx.${default}"
  exit 1
}

cd imx-boot-tools/

# Build ATF
cd imx-atf/
source ${toolchain_source}
unset LDFLAGS
make PLAT=imx8mp bl31 || {
# ?????? make PLAT=imx8mp IMX_BOOT_UART_BASE=0x30890000 IMX_BOOT_UART_BASE=0x30860000 LDFLAGS= bl31
  echo -e "${red}Error: Compile imx-atf.${default}"
  exit 1
}
cp build/imx8mp/release/bl31.bin ..
cd ..

# Copy U-Boot binaries
cp ../tools/mkimage mkimage_uboot
cp ../u-boot.bin .
cp ../u-boot-nodtb.bin ../spl/u-boot-spl.bin ../arch/arm/dts/imx8mp-var-dart-dt8mcustomboard.dtb ../arch/arm/dts/imx8mp-var-som-symphony.dtb .
# ?????? cp pco-sko-sdcard.dtb ...

# Build boot image
# ????????????? cp ../$ddr_firmware/firmware/ddr/synopsys/lpddr4* ../imx-mkimage/iMX8M/  # 2
make -f soc.mak clean
make -f soc.mak SOC=iMX8MP SOC_DIR=imx-boot-tools \
		dtbs="imx8mp-var-dart-dt8mcustomboard.dtb imx8mp-var-som-symphony.dtb" \
		MKIMG=./mkimage_imx8 PAD_IMAGE=./pad_image.sh \
		CC=gcc OUTIMG=imx-boot-sd.bin flash_evk  || {
	echo -e "${red}Error: Compile mk-image.${default}"
	exit 1
}

echo -e "\n"
ls -al imx-boot-sd.bin
#> 1440496 B

if [ ! -f "imx-boot-sd.bin" ]; then
	echo -e "${red}Error: File 'imx-boot-sd.bin' not found.${default}"
	exit 1
fi



# scp imx-boot-tools/imx-mkimage/iMX95/imx-boot root@192.168.3.11:/root/
# ssh root@192.168.3.11 "sd_card=/dev/mmcblk1; dd if=/root/imx-boot of=\${sd_card} bs=1K seek=32 conv=fsync; sync"

exit 0
