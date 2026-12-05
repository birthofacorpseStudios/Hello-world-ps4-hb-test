#include <orbis/libkernel.h>

int main(void)
{
    // Stay alive for 30 seconds so the PS4 sees a running app,
    // not an app that started and died instantly.
    sceKernelSleep(30);
    return 0;
}
