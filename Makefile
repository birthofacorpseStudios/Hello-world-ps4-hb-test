OO_PS4_TOOLCHAIN ?= /home/runner/PS4Toolchain
TITLE := Hello World
TITLE_ID := CUSA99999
CONTENT_ID := IV0000-CUSA99999_00-HELLOWORLD000000

CC := clang
LD := ld.lld
CREATE_FSELF := $(OO_PS4_TOOLCHAIN)/bin/linux/create-fself
CREATE_GP4 := $(OO_PS4_TOOLCHAIN)/bin/linux/create-gp4
PKGTOOL := $(OO_PS4_TOOLCHAIN)/bin/linux/PkgTool.Core

CFLAGS := --target=x86_64-pc-freebsd-elf -c -ffreestanding -fPIC -fPIE -I$(OO_PS4_TOOLCHAIN)/include -I$(OO_PS4_TOOLCHAIN)/include/c++/v1 -funwind-tables -fuse-init-array
LDFLAGS := -m elf_x86_64 -pie --script $(OO_PS4_TOOLCHAIN)/link.x --eh-frame-hdr $(OO_PS4_TOOLCHAIN)/lib/crt1.o -L$(OO_PS4_TOOLCHAIN)/lib -lSceVideoOut -lScePad -lSceSystemService -lkernel -lc

all: pkg

hello_world.elf: main.o
	$(LD) $(LDFLAGS) main.o -o hello_world.elf

main.o: main.c
	$(CC) $(CFLAGS) main.c -o main.o

eboot.bin: hello_world.elf
	$(CREATE_FSELF) -in=hello_world.elf -out=hello_world.oelf -eboot=eboot.bin -paid 0x3800000000000011 -ptype fake -authinfo 0x0100000000000031000000008003002000ff000000000000000000000000000000000000000000000000004000400040000000000000004002000000000080000040ffff000000f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
	python3 -c "import struct; d=open('eboot.bin','rb').read(); print('SELF size:', len(d)); print('magic:', d[:4].hex()); print('version:', hex(struct.unpack('<I', d[4:8])[0]), 'flags:', hex(struct.unpack('<I', d[8:12])[0]), 'category:', hex(struct.unpack('<I', d[12:16])[0])); print('program_type:', hex(struct.unpack('<Q', d[16:24])[0]), 'content_size:', struct.unpack('<Q', d[24:32])[0]); print('header_size@0x28:', struct.unpack('<Q', d[0x28:0x30])[0], 'meta_size@0x30:', struct.unpack('<Q', d[0x30:0x38])[0], 'file_size@0x38:', struct.unpack('<Q', d[0x38:0x40])[0]); needle=bytes.fromhex('0100000000000031'); off=d.find(needle); print('authinfo head offset:', hex(off) if off>=0 else 'NOT FOUND'); print('bytes at authinfo offset:', d[off:off+152].hex() if off>=0 else ''); print('paid offset:', hex(d.find(bytes.fromhex('1100000000000038'))))"
	ls -lh eboot.bin

sce_sys/icon0.png:
	mkdir -p sce_sys
	if [ -f icon0.png ]; then cp icon0.png sce_sys/icon0.png; echo "USING ASTRO ICON"; else python3 -c "import zlib,struct; w,h=512,512; raw=b''.join(b'\x00'+b'\x00\x00\xff\xff'*w for _ in range(h)); ch=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff); png=b'\x89PNG\r\n\x1a\n'; png+=ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0)); png+=ch(b'IDAT',zlib.compress(raw)); png+=ch(b'IEND',b''); open('sce_sys/icon0.png','wb').write(png)"; fi
	python3 -c "import struct; d=open('sce_sys/icon0.png','rb').read(); print('icon bytes:',len(d)); assert d[:8]==b'\x89PNG\r\n\x1a\n', 'BAD PNG MAGIC'"
	ls -lh sce_sys/icon0.png

sce_sys/param.sfo: sce_sys/icon0.png
	mkdir -p sce_sys output
	$(PKGTOOL) sfo_new sce_sys/param.sfo
	$(PKGTOOL) sfo_setentry --value "$(TITLE)" --type string --maxsize 128 sce_sys/param.sfo TITLE
	$(PKGTOOL) sfo_setentry --value "$(TITLE_ID)" --type string --maxsize 12 sce_sys/param.sfo TITLE_ID
	$(PKGTOOL) sfo_setentry --value "$(CONTENT_ID)" --type string --maxsize 48 sce_sys/param.sfo CONTENT_ID
	$(PKGTOOL) sfo_setentry --value "gd" --type string --maxsize 4 sce_sys/param.sfo CATEGORY
	$(PKGTOOL) sfo_setentry --value "obs" --type string --maxsize 4 sce_sys/param.sfo FORMAT
	$(PKGTOOL) sfo_setentry --value "01.00" --type string --maxsize 8 sce_sys/param.sfo VERSION
	$(PKGTOOL) sfo_setentry --value "01.00" --type string --maxsize 8 sce_sys/param.sfo APP_VER
	$(PKGTOOL) sfo_setentry --value "0" --type integer sce_sys/param.sfo APP_TYPE
	$(PKGTOOL) sfo_setentry --value "0" --type integer sce_sys/param.sfo ATTRIBUTE
	$(PKGTOOL) sfo_setentry --value "0" --type integer sce_sys/param.sfo PARENTAL_LEVEL
	$(PKGTOOL) sfo_setentry --value "16777216" --type integer sce_sys/param.sfo SYSTEM_VER
	$(PKGTOOL) sfo_listentries sce_sys/param.sfo

project.gp4: sce_sys/param.sfo eboot.bin
	$(CREATE_GP4) -out project.gp4 --content-id=$(CONTENT_ID) --files "eboot.bin sce_sys/param.sfo sce_sys/icon0.png"
	echo "--- project.gp4 full ---"
	cat project.gp4

pkg: project.gp4
	$(PKGTOOL) pkg_build project.gp4 output
	ls -lh output/
	sha256sum output/*.pkg
	echo "--- validate ---"
	$(PKGTOOL) pkg_validate output/*.pkg
	echo "--- list entries ---"
	$(PKGTOOL) pkg_listentries output/*.pkg
	echo "--- round-trip extract test ---"
	rm -rf /tmp/pkgtest && mkdir -p /tmp/pkgtest
	$(PKGTOOL) pkg_extract output/*.pkg /tmp/pkgtest
	find /tmp/pkgtest -type f -exec ls -lh {} \;
	echo "===== OUTPUT ====="
	ls -lh *.pkg *.elf eboot.bin 2>/dev/null || find . -maxdepth 3 -name "*.pkg" -o -name "eboot.bin" | head -n 20

clean:
	rm -rf *.o *.elf *.oelf eboot.bin sce_sys output project.gp4
