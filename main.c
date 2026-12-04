// hello_world - safe test for OpenOrbis 【entity-PS4¦canonical_name=PS4】 Toolchain
// Does ONLY: draw, wait for CIRCLE or 30s timeout, exit cleanly
// No system writes. No network. No kernel access.
// No Linux libc - only 【entity-PS4¦canonical_name=PS4】 headers.

#include <orbis/libkernel.h>
#include <orbis/VideoOut.h>
#include <orbis/Pad.h>
#include <orbis/SystemService.h>

#define WIDTH 1920
#define HEIGHT 1080

static unsigned int framebuffer[WIDTH * HEIGHT];

static void my_memset(void *dst, unsigned char val, unsigned int len) {
    unsigned char *p = (unsigned char *)dst;
    for (unsigned int i = 0; i < len; i++) p[i] = val;
}

static void draw_placeholder() {
    for (int y = 0; y < HEIGHT; y++) {
        for (int x = 0; x < WIDTH; x++) {
            framebuffer[y * WIDTH + x] = 0xFF101840;
        }
    }
    for (int y = 440; y < 640; y++) {
        for (int x = 660; x < 1260; x++) {
            framebuffer[y * WIDTH + x] = 0xFFFFFFFF;
        }
    }
}

int main(int argc, char *argv[]) {
    int videoOut = sceVideoOutOpen(0, SCE_VIDEO_OUT_BUS_TYPE_MAIN, 0, 0);
    if (videoOut < 0) return -1;

    OrbisVideoOutConfig config;
    my_memset(&config, 0, sizeof(config));
    config.width = WIDTH;
    config.height = HEIGHT;
    config.format = SCE_VIDEO_OUT_PIXEL_FORMAT_A8R8G8B8_SRGB;
    config.tilingMode = SCE_VIDEO_OUT_TILING_MODE_LINEAR;
    config.aspectRatio = SCE_VIDEO_OUT_ASPECT_RATIO_16_9;

    sceVideoOutSetBufferAttribute(&config, SCE_VIDEO_OUT_PIXEL_FORMAT_A8R8G8B8_SRGB,
        SCE_VIDEO_OUT_TILING_MODE_LINEAR, SCE_VIDEO_OUT_ASPECT_RATIO_16_9,
        WIDTH, HEIGHT, WIDTH);

    void *addr = framebuffer;
    int bufferIndex = 0;
    sceVideoOutRegisterBuffers(videoOut, 0, &addr, 1, &config, 0);

    scePadInit();
    int padHandle = scePadOpen(0, 0, 0, 0);
    
    unsigned long long startTick = sceKernelGetProcessTime();
    int shouldExit = 0;

    while (!shouldExit) {
        draw_placeholder();
        sceVideoOutSubmitFlip(videoOut, bufferIndex, SCE_VIDEO_OUT_FLIP_MODE_VSYNC, 0);
        bufferIndex = (bufferIndex + 1) % 1;

        OrbisPadData pad;
        my_memset(&pad, 0, sizeof(pad));
        if (scePadRead(padHandle, &pad, 1) == 0) {
            if (pad.buttons & ORBIS_PAD_BUTTON_CIRCLE) { shouldExit = 1; break; }
            if (pad.buttons & ORBIS_PAD_BUTTON_OPTIONS) { shouldExit = 1; break; }
        }

        unsigned long long now = sceKernelGetProcessTime();
        if ((now - startTick) > (30 * 1000 * 1000)) { shouldExit = 1; break; }

        sceKernelUsleep(16000);
    }

    if (padHandle >= 0) scePadClose(padHandle);
    sceVideoOutClose(videoOut);
    sceSystemServiceLoadExec("NPXS20119", 0);
    return 0;
}
