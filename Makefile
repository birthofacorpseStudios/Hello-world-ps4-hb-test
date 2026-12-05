# Hello World - OpenOrbis PS4 Toolchain - FLAT repo version
TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
TARGET := hello_world
CONTENT_ID := IV0000-CUSA00001_00-HELLOWORLD000000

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
	$(TOOLCHAIN)/bin/linux/create-fself -in=$(TARGET).elf -out=$(TARGET).oelf -eboot=eboot.bin --paid 0x3800000000000011

pkg: eboot.bin
	mkdir -p sce_sys output
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_new sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "Hello World" --type string sce_sys/param.sfo TITLE
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "CUSA00001" --type string sce_sys/param.sfo TITLE_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "$(CONTENT_ID)" --type string sce_sys/param.sfo CONTENT_ID
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "gd" --type string sce_sys/param.sfo CATEGORY
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "01.00" --type string sce_sys/param.sfo VERSION
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_setentry --value "01.00" --type string sce_sys/param.sfo APP_VER
	$(TOOLCHAIN)/bin/linux/PkgTool.Core sfo_listentries sce_sys/param.sfo
	$(TOOLCHAIN)/bin/linux/create-gp4 -out project.gp4 --content-id=$(CONTENT_ID) --files "eboot.bin sce_sys/param.sfo"
	cat project.gp4
	$(TOOLCHAIN)/bin/linux/PkgTool.Core pkg_build project.gp4 output
	ls -lh output/

clean:
	rm -f *.o *.elf *.oelf eboot.bin project.gp4
	rm -rf sce_sys output
