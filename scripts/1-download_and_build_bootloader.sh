# -------------------- Set variables --------------------
toolchain_source=/opt/fslc-xwayland/4.0/environment-setup-armv8a-fslc-linux
toolchain_sysroot=/opt/fslc-xwayland/4.0/sysroots/armv8a-fslc-linux

default="\e[0m"
red="\e[31m"
yellow="\e[33m"


# Download U-boot
git clone --depth 1 https://github.com/varigit/uboot-imx.git -b lf_v2022.04_var02

if [ ! -d "uboot-imx/" ]; then
	echo -e "${red}Error: Folder 'uboot-imx/' not found.${default}"
	exit 1
fi

mv uboot-imx/{*,.*} .
rmdir uboot-imx/

source ${toolchain_source}

# Cleanup everything
make mrproper

make imx8mp_var_dart_defconfig

# Build U-Boot
make -j$(nproc) || {
	echo -e "${red}Error: Compile uboot-imx.${default}"
	exit 1
}

mkdir imx-boot-tools/
cd imx-boot-tools/

# Download DDR firmware
wget https://www.nxp.com/lgfiles/NMG/MAD/YOCTO/firmware-imx-8.18.bin

if [ ! -f "firmware-imx-8.18.bin" ]; then
	echo -e "${red}Error: File 'firmware-imx-8.18.bin' not found.${default}"
	exit 1
fi

chmod +x firmware-imx-8.18.bin
./firmware-imx-8.18.bin
#> q, q, y, Enter
rm firmware-imx-8.18.bin

if [ ! -d "firmware-imx-8.18/" ]; then
	echo -e "${red}Error: Folder 'firmware-imx-8.18/' not found.${default}"
	exit 1
fi

cp firmware-imx-8.18/firmware/ddr/synopsys/* .

# Download imx_mkimage
git clone --depth 1 https://github.com/nxp-imx/imx-mkimage -b lf-5.15.71_2.2.0
cp imx-mkimage/iMX8M/*.c imx-mkimage/iMX8M/*.sh  imx-mkimage/scripts/*.sh .
cp dtb_check.sh ../scripts/

# Download ATF
git clone --depth 1 https://github.com/varigit/imx-atf -b lf_v2.6_var02 

if [ ! -d "imx-mkimage/" ]; then
	echo -e "${red}Error: Folder 'imx-mkimage/' not found.${default}"
	exit 1
fi

git clone --depth 1 https://github.com/varigit/meta-variscite-bsp -b kirkstone-var02
if [ ! -d "meta-variscite-bsp/" ]; then
	echo -e "${red}Error: Folder 'meta-variscite-bsp/' not found.${default}"
	exit 1
fi

cd imx-mkimage/

git apply ../meta-variscite-bsp/recipes-bsp/imx-mkimage/imx-boot/0001-iMX8M-soc-allow-dtb-override.patch  
git apply ../meta-variscite-bsp/recipes-bsp/imx-mkimage/imx-boot/0002-iMX8M-soc-change-padding-of-DDR4-and-LPDDR4-DMEM-fir.patch
rm *.patch
cp iMX8M/soc.mak ..
cd ..

# Build ATF
cd imx-atf/
source ${toolchain_source}
unset LDFLAGS
make PLAT=imx8mp bl31 || {
	echo -e "${red}Error: Compile imx-atf.${default}"
	exit 1
}
cp build/imx8mp/release/bl31.bin ..
cd ..

# Copy U-Boot binaries
cp ../tools/mkimage mkimage_uboot
cp ../u-boot.bin .
cp ../u-boot-nodtb.bin ../spl/u-boot-spl.bin ../arch/arm/dts/imx8mp-var-dart-dt8mcustomboard.dtb ../arch/arm/dts/imx8mp-var-som-symphony.dtb .

# Build boot image
make -f soc.mak clean
make -f soc.mak  SOC=iMX8MP SOC_DIR=imx-boot-tools \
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
