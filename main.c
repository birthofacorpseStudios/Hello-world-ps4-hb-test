#include <stdio.h>
#include <unistd.h>

int main(void)
{
    // Stay alive ~30 seconds, then exit cleanly.
    // No PS4-specific headers here - plain C only, so this
    // compiles with the OpenOrbis toolchain as-is.
    // If this stays on a black screen for 30s with NO
    // corrupted dialog, the EBOOT launches. That is the test.
    for (int i = 0; i < 1800; i++)
    {
        usleep(16666);
    }
    return 0;
}
