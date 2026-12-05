#include <kernel.h>

int main(void)
{
    // Bare minimum: no video init, no pad init.
    // If THIS still shows the Close Application dialog,
    // the crash is in the ELF / linking, not in our code.
    // If THIS works, the video/pad calls were the crash.
    for (int i = 0; i < 1800; i++)
    {
        sceKernelUsleep(16666);
    }
    return 0;
}
