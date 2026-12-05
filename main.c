#include <orbis/libkernel.h>

int main(void)
{
    // Stay alive for 30 seconds so the PS4 sees a running app,
    // not an app that started and died instantly.
    // sceKernelSleep takes seconds.
    sceKernelSleep(30);

    // Clean exit through the kernel, not a bare return from main.
    sceKernelExitProcess(0);
    return 0;
}
