# Hello World - OpenOrbis PS4 Toolchain - FLAT repo version
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
TARGET := hello_world

CC := clang
LD := ld.lld

CFLAGS := --target=x86_64-pc-freebsd-elf -c -ffreestanding -fPIC -fPIE
CFLAGS += -I$(TOOLCHAIN)/include -I$(TOOLCHAIN)/include/c++/v1
CFLAGS += -funwind-tables -fuse-init-array
LDFLAGS := -m elf_x86_64 -pie --eh-frame-hdr
LIBS := -L$(TOOLCHAIN)/lib -lSceVideoOut -lScePad -lSceSystemService -lkernel -lc

all: $(TARGET).elf $(TARGET).oelf eboot.bin pkg

$(TARGET).elf: main.c
	$(CC) $(CFLAGS) main.c -o main.o
	$(LD) $(LDFLAGS) $(TOOLCHAIN)/lib/crt1.o main.o $(LIBS) -o $(TARGET).elf

$(TARGET).oelf: $(TARGET).elf
	$(TOOLCHAIN)/bin/linux/create-oelf -in=$(TARGET).elf -out=$(TARGET).oelf

eboot.bin: $(TARGET).oelf
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET).oelf -eboot=eboot.bin

pkg: eboot.bin
	mkdir -p sce_sys output
	$(TOOLCHAIN)/bin/linux/create-gp4 --content-id IV0000-HELLOW00001_00-HELLOWORLD000000 --passcode 00000000000000000000000000000000 sce_sys/param.sfo eboot.bin || true
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_build project.gp4 ./output || true

clean:
	rm -f *.o *.elf *.oelf eboot.bin project.gp4
