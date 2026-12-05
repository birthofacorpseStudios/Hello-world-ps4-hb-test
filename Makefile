TARGET := hello_world
TITLE := Hello World
TITLE_ID := BOCS00001
CONTENT_ID := IV0000-BOCS00001_00-HELLOWORLD0000000
CATEGORY := gd
FORMAT := obs
VERSION := 01.00
APP_VER := 01.00
SYSTEM_VER := 16777216

TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
CC := clang
LD := ld.lld

CFLAGS := --target=x86_64-pc-freebsd12-elf -c -ffreestanding -fPIC -fPIE -I$(TOOLCHAIN)/include -I$(TOOLCHAIN)/include/c++/v1 -funwind-tables -fuse-init-array -D__PS4__
LDFLAGS := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x --eh-frame-hdr -L$(TOOLCHAIN)/lib -lSceVideoOut -lScePad -lSceSystemService -lkernel -lc $(TOOLCHAIN)/lib/crt1.o

all: output/$(CONTENT_ID).pkg

main.o: main.c
	$(CC) $(CFLAGS) main.c -o main.o

$(TARGET).elf: main.o
	$(LD) $(LDFLAGS) main.o -o $(TARGET).elf

eboot.bin: $(TARGET).elf
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET).elf -out=$(TARGET).oelf -eboot=eboot.bin -paid 0x3800000000000011 -ptype fake

sce_sys/param.sfo:
	mkdir -p sce_sys output
	if [ -f icon0.png ]; then cp icon0.png sce_sys/icon0.png; echo "USING ASTRO ICON"; fi
	python3 -c "import struct; d=open('sce_sys/icon0.png','rb').read(); print('icon bytes:',len(d)); assert d[:8]==b'\x89PNG\r\n\x1a\n', 'BAD PNG MAGIC'"
	ls -lh sce_sys/icon0.png
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_new sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(TITLE)" --type string --maxsize 128 sce_sys/param.sfo TITLE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(TITLE_ID)" --type string --maxsize 12 sce_sys/param.sfo TITLE_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(CONTENT_ID)" --type string --maxsize 48 sce_sys/param.sfo CONTENT_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(CATEGORY)" --type string --maxsize 4 sce_sys/param.sfo CATEGORY
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(FORMAT)" --type string --maxsize 4 sce_sys/param.sfo FORMAT
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(VERSION)" --type string --maxsize 8 sce_sys/param.sfo VERSION
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(APP_VER)" --type string --maxsize 8 sce_sys/param.sfo APP_VER
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo APP_TYPE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo ATTRIBUTE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo PARENTAL_LEVEL
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(SYSTEM_VER)" --type integer sce_sys/param.sfo SYSTEM_VER
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_listentries sce_sys/param.sfo

project.gp4: eboot.bin sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/create-gp4 -out project.gp4 --content-id=$(CONTENT_ID) --files "eboot.bin sce_sys/param.sfo sce_sys/icon0.png"
	echo "--- project.gp4 full ---"
	cat project.gp4

output/$(CONTENT_ID).pkg: project.gp4
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_build project.gp4 output
	ls -lh output/
	sha256sum output/*.pkg
	echo "--- validate ---"
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_validate output/*.pkg
	echo "--- list entries ---"
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_listentries output/*.pkg
	echo "--- round-trip extract test ---"
	rm -rf /tmp/pkgtest && mkdir -p /tmp/pkgtest
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_extract output/*.pkg /tmp/pkgtest
	find /tmp/pkgtest -type f -exec ls -lh {} \;

clean:
	rm -rf sce_sys output project.gp4 eboot.bin $(TARGET).elf $(TARGET).oelf main.o
