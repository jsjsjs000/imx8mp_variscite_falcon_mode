#!/bin/bash

default="\e[0m"
red="\e[31m"
yellow="\e[33m"

if [ ! -d "imx-boot-tools/imx-atf/" ]; then
	echo -e "${red}Folder 'imx-boot-tools/imx-atf/' not found.${default}"
	exit 1
fi
if [ ! -d "imx-boot-tools/imx-mkimage/" ]; then
	echo -e "${red}Folder 'imx-boot-tools/imx-mkimage/' not found.${default}"
	exit 1
fi
if [ ! -d "uboot-imx/" ]; then
	echo -e "${red}Folder 'uboot-imx/' not found.${default}"
	exit 1
fi
# if [ ! -d "patches/" ]; then
# 	echo -e "${red}Folder 'patches/' not found.${default}"
# 	exit 1
# fi

exit 0




cp patches/0001-falcon-mode-variscite-imx8mp-u-boot.patch uboot-imx/
cp patches/0001-falcon-mode-variscite-imx8mp-atf.patch imx-boot-tools/imx-atf/
cp patches/0001-falcon-mode-variscite-imx8mp-mkimage.patch imx-boot-tools/imx-mkimage/

cd uboot-imx/
git apply 0001-falcon-mode-variscite-imx8mp-u-boot.patch
cd ..

cd imx-boot-tools/imx-atf/
git apply 0001-falcon-mode-variscite-imx8mp-atf.patch
cd ..

cd imx-boot-tools/imx-mkimage/
git apply 0001-falcon-mode-variscite-imx8mp-mkimage.patch
cd ..



#define CONFIG_SYS_SPL_ARGS_ADDR 0x48000000 -> 0x43000000
SPL -> 0x920000
ATF umieszczamy pod adresem -> 0x00970000;
przygotowany Device Tree umieszczamy pod adresem -> 0x43000000;

Moving Image from 0x40480000 to 0x40600000, end=424a0000
## Flattened Device Tree blob at 43000000
   Booting using the fdt blob at 0x43000000
   Using Device Tree in place at 0000000043000000, end 00000000430133dc
