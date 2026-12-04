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

// HELLO WORLD - 【entity-PS4¦canonical_name=PS4】 - OpenOrbis
// Install via GoldHEN, shows HELLO WORLD, CIRCLE exits, 30s auto-exit
// No system writes, no network, no kernel access

int main(void) {
    // VideoOut - open main bus
    int videoOut = sceVideoOutOpen(0, 0, 0, NULL);
    if (videoOut < 0) {
        return 0;
    }

    // Buffer attribute - this is the struct sceVideoOutSetBufferAttribute wants
    OrbisVideoOutBufferAttribute attr;
    my_memset(&attr, 0, sizeof(attr));
    sceVideoOutSetBufferAttribute(&attr,
        ORBIS_VIDEO_OUT_PIXEL_FORMAT_A8R8G8B8_SRGB,
        ORBIS_VIDEO_OUT_TILING_MODE_LINEAR,
        ORBIS_VIDEO_OUT_ASPECT_RATIO_16_9,
        1920, 1080, 1920 * 4);

    // Configuration - this is the struct sceVideoOutRegisterBuffers wants
    OrbisVideoOutConfiguration config;
    my_memset(&config, 0, sizeof(config));
    config.tilingMode = ORBIS_VIDEO_OUT_TILING_MODE_LINEAR;
    config.aspectRatio = ORBIS_VIDEO_OUT_ASPECT_RATIO_16_9;
    config.width = 1920;
    config.height = 1080;
    config.pitch = 1920 * 4;
    config.pixelFormat = ORBIS_VIDEO_OUT_PIXEL_FORMAT_A8R8G8B8_SRGB;

    // One framebuffer, 1920x1080x4
    static uint8_t framebuffer[1920 * 1080 * 4];
    // Fill dark blue background
    for (int i = 0; i < 1920 * 1080; i++) {
        framebuffer[i * 4 + 0] = 0x20; // B
        framebuffer[i * 4 + 1] = 0x20; // G
        framebuffer[i * 4 + 2] = 0x80; // R
        framebuffer[i * 4 + 3] = 0xFF; // A
    }
    // Simple white block in the middle as HELLO WORLD placeholder
    // Full text rendering comes after this test passes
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
    sceVideoOutRegisterBuffers(videoOut, 0, &addr, 1, &config, 0);

    // Pad - open first controller
    int pad = scePadOpen(0, 0, 0, NULL);
    OrbisPadData padData;
    my_memset(&padData, 0, sizeof(padData));

    // Main loop - 30 seconds max, CIRCLE exits
    // ~1800 frames at 60fps = 30s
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
