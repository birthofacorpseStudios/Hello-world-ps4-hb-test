# Hello World - OpenOrbis PS4 Toolchain - FLAT repo version
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
TARGET := hello_world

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
	ls -lh $(TARGET).elf

eboot.bin: $(TARGET).elf
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET).elf -out=$(TARGET).oelf -eboot=eboot.bin --paid 0x3800000000000011
	ls -lh eboot.bin $(TARGET).oelf

pkg: eboot.bin
	@echo "--- PkgTool help ---"
	$(TOOLCHAIN)/bin/linux/PkgTool.Core --help || $(TOOLCHAIN)/bin/linux/PkgTool.Core help || true
	@echo "--- create-gp4 help ---"
	$(TOOLCHAIN)/bin/linux/create-gp4 --help || $(TOOLCHAIN)/bin/linux/create-gp4 -h || $(TOOLCHAIN)/bin/linux/create-gp4 help || true
	@echo "--- eboot check ---"
	ls -lh eboot.bin
	@echo "PKG STEP IS DIAGNOSTIC ONLY - no PKG built this run"

clean:
	rm -f *.o *.elf *.oelf eboot.bin project.gp4
