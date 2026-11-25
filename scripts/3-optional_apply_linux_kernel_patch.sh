#!/bin/bash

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
cd ..
