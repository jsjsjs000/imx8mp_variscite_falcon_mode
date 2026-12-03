#!/bin/bash

default="\e[0m"
red="\e[31m"
yellow="\e[33m"

patch_dir=$1

if [ ! -d "imx-atf/" ]; then
	echo -e "${red}Folder 'imx-atf/' not found.${default}"
	exit 1
fi
if [ ! -d "imx-mkimage/" ]; then
	echo -e "${red}Folder 'imx-mkimage/' not found.${default}"
	exit 1
fi
if [ ! -d "uboot-imx/" ]; then
	echo -e "${red}Folder 'uboot-imx/' not found.${default}"
	exit 1
fi
if [ ! -d "${patch_dir}/patches/" ]; then
	echo -e "${red}Folder '${patch_dir}/patches/' not found.${default}"
	exit 1
fi

cp ${patch_dir}/patches/0001-falcon-mode-variscite-imx8mp-u-boot.patch uboot-imx/
cp ${patch_dir}/patches/0001-falcon-mode-variscite-imx8mp-atf.patch imx-atf/
cp ${patch_dir}/patches/0001-falcon-mode-variscite-imx8mp-mkimage.patch imx-mkimage/

cd uboot-imx/
git apply 0001-falcon-mode-variscite-imx8mp-u-boot.patch
cd ..

cd imx-atf/
git apply 0001-falcon-mode-variscite-imx8mp-atf.patch
cd ..

cd imx-mkimage/
git apply 0001-falcon-mode-variscite-imx8mp-mkimage.patch
cd ..
