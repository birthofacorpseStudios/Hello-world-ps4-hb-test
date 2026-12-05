OO_PS4_TOOLCHAIN ?= /home/runner/PS4Toolchain
TITLE := Hello World
TITLE_ID := BOCS00001
CONTENT_ID := IV0000-BOCS00001_00-HELLOWORLD000000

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
	$(CREATE_FSELF) -in=hello_world.elf -out=hello_world.oelf -eboot=eboot.bin -paid 0x3800000000000011 -ptype fake
	ls -lh eboot.bin

sce_sys/icon0.png:
	mkdir -p sce_sys
	if [ -f icon0.png ]; then cp icon0.png sce_sys/icon0.png; echo "USING ASTRO ICON"; else python3 -c "import zlib,struct; w,h=512,512; raw=b''.join(b'\x00'+b'\x00\x00\xff\xff'*w for _ in range(h)); ch=lambda t,d: struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff); png=b'\x89PNG\r\n\x1a\n'; png+=ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0)); png+=ch(b'IDAT',zlib.compress(raw)); png+=ch(b'IEND',b''); open('sce_sys/icon0.png','wb').write(png)"; fi
	python3 -c "import struct; d=open('sce_sys/icon0.png','rb').read(); print('icon bytes:',len(d),'magic:',d[:8]); assert d[:8]==b'\x89PNG\r\n\x1a\n', 'BAD PNG MAGIC'"
	ls -lh sce_sys/icon0.png

sce_sys/param.sfo: sce_sys/icon0.png
	mkdir -p sce_sys output
	$(PKGTOOL) sfo_new sce_sys/param.sfo
	$(PKGTOOL) sfo_setentry --value "$(TITLE)" --type string --maxsize 128 sce_sys/param.sfo TITLE
