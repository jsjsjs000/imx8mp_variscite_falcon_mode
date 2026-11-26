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

# Variscite SDK toolchain
source ${toolchain_source}
set sysroot ${toolchain_sysroot}

sleep 2


# ----------------------- Phytec 4-compile_and_write_to_sd_card.sh
# echo "-------------------- ATF --------------------"
# cd imx-boot-tools/imx-atf/

# # rm -rf build/
# # make distclean
# make -j16 PLAT=imx8mp IMX_BOOT_UART_BASE=0x30890000 IMX_BOOT_UART_BASE=0x30860000 LDFLAGS= bl31
# cp build/imx8mp/release/bl31.bin ../imx-mkimage/iMX8M/  # 1
# cd ..

# if [ ! -f imx-atf/build/imx8mp/release/bl31.bin ]; then
# 	echo -e "${red}Error: File imx-atf/build/imx8mp/release/bl31.bin not exists.${default}"
# 	exit 1
# else
# 	echo -e "${yellow}"
# 	ls -al imx-atf/build/imx8mp/release/bl31.bin
# 	echo -e "${default}"
# fi

# echo "-------------------- U-boot --------------------"
# cd uboot-imx/
# # Device Tree:
# #   uboot-imx/arch/arm/dts/imx8mp-phyboard-pollux-rdk.dts
# #   uboot-imx/arch/arm/dts/imx8mp-phycore-som.dtsi
# #   uboot-imx/arch/arm/dts/imx8mp.dtsi
# # make distclean  # 4
# make phycore-imx8mp_defconfig
# cp ../$ddr_firmware/firmware/ddr/synopsys/lpddr4* .
# make -j $(nproc --all)

# if [ ! -f u-boot.bin ]; then
# 	echo -e "${red}Error: File uboot-imx/u-boot.bin not exists.${default}"
# 	exit 1
# fi
# if [ ! -f u-boot-spl-ddr.bin ]; then
# 	echo -e "${red}Error: File uboot-imx/u-boot-spl-ddr.bin not exists.${default}"
# 	exit 1
# fi

# cp u-boot*.bin ../imx-mkimage/iMX8M/  # 5
# cp spl/u-boot-spl*.bin ../imx-mkimage/iMX8M/
# cp arch/arm/dts/imx8mp-phyboard-pollux-rdk.dtb ../imx-mkimage/iMX8M/  # 6
# cp tools/mkimage ../imx-mkimage/iMX8M/mkimage_uboot  # 7
# cd ..

# echo "-------------------- mkimage --------------------"
# cd imx-mkimage/  # 8
# cp ../$ddr_firmware/firmware/ddr/synopsys/lpddr4* ../imx-mkimage/iMX8M/  # 2
# # cp ../$ddr_firmware/firmware/hdmi/cadence/signed_hdmi_imx8m.bin ../imx-mkimage/iMX8M/
# make SOC=iMX8MP dtbs=imx8mp-phyboard-pollux-rdk.dtb flash_evk

# if [ "${normal_falcon}" == "falcon" ]; then
# 	make SOC=iMX8MP dtbs=imx8mp-phyboard-pollux-rdk.dtb flash_evk_falcon
# fi
# cd ..

# if [ ! -f imx-mkimage/iMX8M/flash.bin ]; then
# 	echo -e "${red}Error: File imx-mkimage/iMX8M/flash.bin not exists.${default}"
# 	exit 1
# else
# 	echo -e "${yellow}"
# 	ls -al imx-mkimage/iMX8M/flash.bin
# 	echo -e "${default}"
# fi





# ---------------------- standard rebuild bootloader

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





# ----------------------- Phytec 4-compile_and_write_to_sd_card.sh - cd.

# if [ "${kernel_yocto}" == "kernel" ]; then
# 	echo "-------------------- Linux Kernel standalone --------------------"
# 	cd ${kernel_dir}/
# 	if [ ! -f .config ]; then
# 		make imx_v8_defconfig imx8_phytec_distro.config imx8_phytec_platform.config
make imx_v8_defconfig imx8_phytec_distro.config imx8_phytec_platform.config
# 	fi

# 	make -j $(nproc --all) all
make -j $(nproc --all) all

# 	if [ ! -f arch/arm64/boot/Image ]; then
# 		echo -e "${red}Error: File 'arch/arm64/boot/Image' not exists.${default}"
# 		exit 1
# 	fi

# 	cp arch/arm64/boot/Image ../imx-mkimage/iMX8M/
# 	cd ..
cp arch/arm64/boot/Image ../imx-mkimage/iMX8M/
cd ..
# fi

# if [ "${kernel_yocto}" == "yocto" ]; then
# 	echo "-------------------- Linux Kernel from Yocto --------------------"
# 	if [ ! -f ${yocto_kernel} ]; then
# 		echo -e "${red}Error: File '${yocto_kernel}' not exists.${default}"
# 		exit 1
# 	fi
# 	cp ${yocto_kernel} imx-mkimage/iMX8M/
# fi

# echo "-------------------- copy flash.bin to SD card --------------------"
# sudo dd if=imx-mkimage/iMX8M/flash.bin of=${sdcard} bs=1k seek=32 conv=fsync; sync
sudo dd if=imx-mkimage/iMX8M/flash.bin of=${sdcard} bs=1k seek=32 conv=fsync; sync

# sudo mkdir -p /media/$USER/root/home/root/.falcon/
# if [ "${normal_falcon}" == "normal" ]; then
# 	cp imx-mkimage/iMX8M/flash.bin flash_normal.bin
# 	sudo cp imx-mkimage/iMX8M/flash.bin /media/$USER/root/home/root/.falcon/flash_normal.bin
# fi
# if [ "${normal_falcon}" == "falcon" ]; then
# 	cp imx-mkimage/iMX8M/flash.bin flash_falcon.bin
# 	sudo cp imx-mkimage/iMX8M/flash.bin /media/$USER/root/home/root/.falcon/flash_falcon.bin
cp imx-mkimage/iMX8M/flash.bin flash_falcon.bin
sudo cp imx-mkimage/iMX8M/flash.bin /media/$USER/root/home/root/.falcon/flash_falcon.bin
# fi

# if [ "${normal_falcon}" == "falcon" ]; then
# 	echo -e "-------------------- Device Tree to SD card --------------------"
# 	if [ "${kernel_yocto}" == "kernel" ]; then
# 		if [ ! -f ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_sdcard}.dtb ]; then
# 			echo -e "${red}Error: File '${device_tree_sdcard}.dtb' not exists.${default}"
# 			exit 1
# 		fi
# 		sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/root/home/root/.falcon/
# 		sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/boot/imx8mp-phyboard-pollux-rdk-falcon.dtb
sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/root/home/root/.falcon/
sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/boot/imx8mp-phyboard-pollux-rdk-falcon.dtb

# 		if [ ! -f ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_emmc}.dtb ]; then
# 			echo -e "${red}Error: File '${device_tree_emmc}.dtb' not exists.${default}"
# 			exit 1
# 		fi
# 		sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_emmc}.dtb /media/$USER/root/home/root/.falcon/
sudo cp ${kernel_dir}/arch/arm64/boot/dts/freescale/${device_tree_emmc}.dtb /media/$USER/root/home/root/.falcon/
# 	fi
# 	if [ "${kernel_yocto}" == "yocto" ]; then
# 		if [ ! -f ${yocto_kernel_dir}/dts/freescale/${device_tree_sdcard}.dtb ]; then
# 			echo -e "${red}Error: File '${device_tree_sdcard}.dtb' not exists.${default}"
# 			exit 1
# 		fi
# 		sudo cp ${yocto_kernel_dir}/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/root/home/root/.falcon/
# 		sudo cp ${yocto_kernel_dir}/dts/freescale/${device_tree_sdcard}.dtb /media/$USER/boot/imx8mp-phyboard-pollux-rdk-falcon.dtb

# 		if [ ! -f ${yocto_kernel_dir}/dts/freescale/${device_tree_emmc}.dtb ]; then
# 			echo -e "${red}Error: File '${device_tree_emmc}.dtb' not exists.${default}"
# 			exit 1
# 		fi
# 		sudo cp ${yocto_kernel_dir}/dts/freescale/${device_tree_emmc}.dtb /media/$USER/root/home/root/.falcon/
# 	fi

# 	echo "-------------------- u-boot.itb to SD card --------------------"
# 	if [ ! -f imx-mkimage/iMX8M/u-boot.itb ]; then
# 		echo -e "${red}Error: File imx-mkimage/iMX8M/u-boot.itb not exists.${default}"
# 		exit 1
# 	fi
# 	cp imx-mkimage/iMX8M/u-boot.itb /media/$USER/boot
cp imx-mkimage/iMX8M/u-boot.itb /media/$USER/boot

# 	echo "-------------------- FIT image contains the ATF and the kernel Image --------------------"
# 	cd imx-mkimage/iMX8M/
cd imx-mkimage/iMX8M/

# 	if [ ! -f Image ]; then
# 		echo -e "${red}Error: File 'imx-mkimage/iMX8M/Image' not exists.${default}"
# 		exit 1
# 	fi

# 	chmod +x ../mkimage_fit_atf_kernel.sh
# 	ATF_LOAD_ADDR=0x00970000 KERNEL_LOAD_ADDR=0x40200000 ../mkimage_fit_atf_kernel.sh > Image.its
chmod +x ../mkimage_fit_atf_kernel.sh
ATF_LOAD_ADDR=0x00970000 KERNEL_LOAD_ADDR=0x40200000 ../mkimage_fit_atf_kernel.sh > Image.its

# 	echo "-------------------- FIT binary --------------------"
# 	./mkimage_uboot -E -p 0x3000 -f Image.its Image.itb
# 	cp Image.itb /media/$USER/boot
./mkimage_uboot -E -p 0x3000 -f Image.its Image.itb
cp Image.itb /media/$USER/boot

# 	echo "-------------------- Flattened Device Tree --------------------"
# 	mkimage -A arm -O linux -T kernel -C none -a 0x43FFFFC0 -e 0x44000000 -n "Linux kernel" -d Image uImage
# 	sudo mkdir -p /media/$USER/root/home/root/.falcon/
# 	sudo cp uImage /media/$USER/root/home/root/.falcon/
# 	cd ../..
mkimage -A arm -O linux -T kernel -C none -a 0x43FFFFC0 -e 0x44000000 -n "Linux kernel" -d Image uImage
sudo mkdir -p /media/$USER/root/home/root/.falcon/
sudo cp uImage /media/$USER/root/home/root/.falcon/
cd ../..
# fi

# if [ "${normal_falcon}" == "normal" ]; then
# 	echo "-------------------- Output 6 files --------------------"
# else
# 	echo "-------------------- Output 8 files --------------------"
# fi

# ls -al imx-mkimage/iMX8M/flash.bin
# ls -al imx-atf/build/imx8mp/release/bl31.bin
# ls -al imx-mkimage/iMX8M/u-boot.itb
# if [ "${normal_falcon}" == "falcon" ]; then
# 	ls -al imx-mkimage/iMX8M/Image.its
# 	ls -al imx-mkimage/iMX8M/Image.itb
# fi
# ls -al uboot-imx/spl/u-boot-spl*.bin

ls -al imx-mkimage/iMX8M/flash.bin
ls -al imx-atf/build/imx8mp/release/bl31.bin
ls -al imx-mkimage/iMX8M/u-boot.itb
if [ "${normal_falcon}" == "falcon" ]; then
	ls -al imx-mkimage/iMX8M/Image.its
	ls -al imx-mkimage/iMX8M/Image.itb
fi
ls -al uboot-imx/spl/u-boot-spl*.bin
