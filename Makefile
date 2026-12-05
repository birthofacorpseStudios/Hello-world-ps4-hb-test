# Hello World - OpenOrbis PS4 Toolchain - FLAT repo version
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
TARGET := hello_world
CONTENT_ID := IV0000-BOCS00001_00-HELLOWORLD000000

CC := clang
LD := ld.lld

CFLAGS := --target=x86_64-pc-freebsd-elf -c -ffreestanding -fPIC -fPIE
CFLAGS += -I$(TOOLCHAIN)/include -I$(TOOLCHAIN)/include/c++/v1
CFLAGS += -funwind-tables -fuse-init-array
LDFLAGS := -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x --eh-frame-hdr
LIBS := -L$(TOOLCHAIN)/lib -lSceVideoOut -lScePad -lSceSystemService -lkernel -lc

all: $(TARGET).elf eboot.bin pkg

$(TARGET).elf: main.c
	$(CC) $(CFLAGS) main.c -o main.o
	$(LD) $(LDFLAGS) $(TOOLCHAIN)/lib/crt1.o main.o $(LIBS) -o $(TARGET).elf

eboot.bin: $(TARGET).elf
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET).elf -out=$(TARGET).oelf -eboot=eboot.bin -paid 0x3800000000000011 -ptype fake
	ls -lh eboot.bin

# 512x512 solid blue PNG - PS4 spec size, was 1x1 before
sce_sys/icon0.png:
	mkdir -p sce_sys
	python3 -c "import zlib,struct; w,h=512,512; raw=b''.join(b'\x00'+b'\x00\x00\xff\xff'*w for _ in range(h)); ch=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff); png=b'\x89PNG\r\n\x1a\n'; png+=ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0)); png+=ch(b'IDAT',zlib.compress(raw)); png+=ch(b'IEND',b''); open('sce_sys/icon0.png','wb').write(png)"
	python3 -c "import struct; d=open('sce_sys/icon0.png','rb').read(); print('icon bytes:',len(d),'magic:',d[:8]); assert d[:8]==b'\x89PNG\r\n\x1a\n', 'BAD PNG MAGIC'"
	ls -lh sce_sys/icon0.png

pkg: eboot.bin sce_sys/icon0.png
	mkdir -p sce_sys output
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_new sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "Hello World" --type string --maxsize 128 sce_sys/param.sfo TITLE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "BOCS00001" --type string --maxsize 12 sce_sys/param.sfo TITLE_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(CONTENT_ID)" --type string --maxsize 48 sce_sys/param.sfo CONTENT_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "gd" --type string --maxsize 4 sce_sys/param.sfo CATEGORY
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "obs" --type string --maxsize 4 sce_sys/param.sfo FORMAT
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "01.00" --type string --maxsize 8 sce_sys/param.sfo VERSION
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "01.00" --type string --maxsize 8 sce_sys/param.sfo APP_VER
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo APP_TYPE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo ATTRIBUTE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "0" --type integer sce_sys/param.sfo PARENTAL_LEVEL
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "16777216" --type integer sce_sys/param.sfo SYSTEM_VER
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_listentries sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/create-gp4 -out project.gp4 --content-id=$(CONTENT_ID) --files "eboot.bin sce_sys/param.sfo sce_sys/icon0.png"
	@echo "--- project.gp4 full ---"
	cat project.gp4
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_build project.gp4 output
	ls -lh output/
	sha256sum output/*.pkg
	@echo "--- validate ---"
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_validate output/*.pkg
	@echo "--- list entries ---"
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_listentries output/*.pkg
	@echo "--- round-trip extract test ---"
	rm -rf /tmp/pkgtest && mkdir -p /tmp/pkgtest
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_extract output/*.pkg /tmp/pkgtest
	find /tmp/pkgtest -type f -exec ls -lh {} \;

clean:
	rm -f *.o *.elf *.oelf eboot.bin project.gp4
	rm -rf sce_sys output
