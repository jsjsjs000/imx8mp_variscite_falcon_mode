#!/bin/bash

# $$$$ not tested
exit 1

default="\e[0m"
red="\e[31m"
yellow="\e[33m"

if [ ! -d "imx8mp-var-dart-linux/" ]; then
	echo -e "${red}Error: Folder 'imx8mp-var-dart-linux/' not found.${default}"
	exit 1
fi

cp patches/0001-falcon-mode-variscite-imx8mp-linux-imx.patch imx8mp-var-dart-linux/

cd imx8mp-var-dart-linux/
git apply 0001-falcon-mode-variscite-imx8mp-linux-imx.patch

grep -qF 'imx8mp-var-dart-dt8mcustomboard-falcon-emmc.dtb' \
    arch/arm64/boot/dts/freescale/Makefile || \
    printf 'dtb-$(CONFIG_ARCH_MXC) += imx8mp-var-dart-dt8mcustomboard-falcon-emmc.dtb' >> \
    arch/arm64/boot/dts/freescale/Makefile
grep -qF 'imx8mp-var-dart-dt8mcustomboard-falcon-sdcard.dtb' \
    arch/arm64/boot/dts/freescale/Makefile || \
    printf 'dtb-$(CONFIG_ARCH_MXC) += imx8mp-var-dart-dt8mcustomboard-falcon-sdcard.dtb' >> \
    arch/arm64/boot/dts/freescale/Makefile

cd ..
