#include <stdio.h>
#include <stdint.h>
#include <kernel.h>
#include <videoout.h>
#include <pad.h>
#include <systemservice.h>

int main(void)
{
    // Open video so the PS4 has a real window to show.
    // If this fails we still stay alive in the sleep loop below,
    // so the system does NOT see an instant exit.
    int video = sceVideoOutOpen(0, SCE_VIDEO_OUT_BUS_TYPE_MAIN, 0, NULL);
    if (video >= 0)
    {
        SceVideoOutResolution res = { 0 };
        res.width = 1920;
        res.height = 1080;
        sceVideoOutSetResolution(video, &res);
    }

    // Open pad so CIRCLE can exit us.
    int pad = scePadOpen(SCE_USER_SERVICE_USER_ID_SYSTEM, SCE_PAD_PORT_TYPE_STANDARD, 0, NULL);
    (void)pad;

    // Stay alive ~30 seconds, poll CIRCLE, then exit cleanly.
    for (int i = 0; i < 1800; i++)
    {
        if (pad >= 0)
        {
            ScePadData data = { 0 };
            if (scePadReadState(pad, &data) == 0)
            {
                if (data.buttons & SCE_PAD_BUTTON_CIRCLE)
                {
                    break;
                }
            }
        }
        sceKernelUsleep(16666);
    }

    if (pad >= 0)
    {
        scePadClose(pad);
    }
    if (video >= 0)
    {
        sceVideoOutClose(video);
    }
    return 0;
}
