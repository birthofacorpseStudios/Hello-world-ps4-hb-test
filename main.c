#include <orbis/libkernel.h>
#include <orbis/VideoOut.h>
#include <orbis/Pad.h>
#include <orbis/SystemService.h>
#include <stdint.h>
#include <stddef.h>

static void my_memset(void *dst, int v, size_t n) {
    unsigned char *p = (unsigned char *)dst;
    for (size_t i = 0; i < n; i++) p[i] = (unsigned char)v;
}

// PS4 module param - create-fself looks for this section.
// Without it, it hits EOF trying to read the Orbis program headers.
__attribute__((section(".sceModuleParam")))
static const struct {
    uint64_t size;
    uint64_t magic;
    int32_t version;
    int32_t sdkVersion;
    int32_t unk1;
    int32_t unk2;
} sceModuleParam = {
    sizeof(uint64_t) * 2 + sizeof(int32_t) * 4,
    0x1B8D9D7B2B0B0B0BULL,
    1,
    0x05050001,
    0,
    0
};

// Pixel format A8R8G8B8_SRGB as raw value - the header does not
// define ORBIS_VIDEO_OUT_PIXEL_FORMAT_A8R8G8B8_SRGB in this toolchain,
// so we use the value directly instead of guessing a third name.
#define PIXEL_FORMAT_A8R8G8B8_SRGB 0x80000000

// HELLO WORLD - PS4 - OpenOrbis
// Install via GoldHEN, shows HELLO WORLD, CIRCLE exits, 30s auto-exit
// No system writes, no network, no kernel access

int main(void) {
    int videoOut = sceVideoOutOpen(0, 0, 0, NULL);
    if (videoOut < 0) {
        return 0;
    }

    OrbisVideoOutBufferAttribute attr;
    my_memset(&attr, 0, sizeof(attr));
    sceVideoOutSetBufferAttribute(&attr,
        PIXEL_FORMAT_A8R8G8B8_SRGB,
        ORBIS_VIDEO_OUT_TILING_MODE_LINEAR,
        ORBIS_VIDEO_OUT_ASPECT_RATIO_16_9,
        1920, 1080, 1920 * 4);

    static uint8_t framebuffer[1920 * 1080 * 4];
    for (int i = 0; i < 1920 * 1080; i++) {
        framebuffer[i * 4 + 0] = 0x20;
        framebuffer[i * 4 + 1] = 0x20;
        framebuffer[i * 4 + 2] = 0x80;
        framebuffer[i * 4 + 3] = 0xFF;
    }
    for (int y = 500; y < 580; y++) {
        for (int x = 600; x < 1320; x++) {
            int idx = (y * 1920 + x) * 4;
            framebuffer[idx + 0] = 0xFF;
            framebuffer[idx + 1] = 0xFF;
            framebuffer[idx + 2] = 0xFF;
            framebuffer[idx + 3] = 0xFF;
        }
    }

    void *addr = framebuffer;
    sceVideoOutRegisterBuffers(videoOut, 0, &addr, 1, &attr);

    int pad = scePadOpen(0, 0, 0, NULL);
    OrbisPadData padData;
    my_memset(&padData, 0, sizeof(padData));

    for (int frame = 0; frame < 1800; frame++) {
        sceVideoOutSubmitFlip(videoOut, 0, ORBIS_VIDEO_OUT_FLIP_VSYNC, 0);
        if (pad >= 0) {
            if (scePadRead(pad, &padData, 1) > 0) {
                if (padData.buttons & ORBIS_PAD_BUTTON_CIRCLE) {
                    break;
                }
            }
        }
        sceKernelUsleep(16000);
    }

    if (pad >= 0) scePadClose(pad);
    sceVideoOutClose(videoOut);
    return 0;
}
