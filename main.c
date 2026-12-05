#include <unistd.h>

int main(void)
{
    // Bare minimum: no video init, no pad init.
    // usleep + unistd.h is the include that compiled before.
    // If THIS still shows the Close Application dialog,
    // the crash is in the ELF / linking, not in our code.
    for (int i = 0; i < 1800; i++)
    {
        usleep(16666);
    }
    return 0;
}
