#include <orbis/libkernel.h>

int main(void) {
    // Minimal test: do nothing, exit cleanly.
    // No VideoOut, no Pad, no framebuffer.
    // If this exits cleanly, packaging is good and the crash is in video/pad code.
    sceKernelUsleep(2000000); // 2 seconds
    sceKernelExitProcess();
    return 0;
}
