#include <orbis/libkernel.h>

int main(void) {
    // Minimal test: do nothing, exit cleanly by returning from main.
    // No VideoOut, no Pad, no framebuffer, no exit-process call.
    // If this exits cleanly, packaging is good and the crash is in video/pad code.
    sceKernelUsleep(2000000); // 2 seconds
    return 0;
}
