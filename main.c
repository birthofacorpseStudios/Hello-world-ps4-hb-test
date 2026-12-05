#include <orbis/libkernel.h>
#include <orbis/VideoOut.h>
#include <orbis/Pad.h>
#include <orbis/SystemService.h>

int main(void)
{
    // Open video - this is what makes it a real 【entity-PS4¦canonical_name=PS4】 app, not a bare ELF
    OrbisVideoOutConfig config;
    sceVideoOutSetBufferAttribute(&config.attribute, 0x80000000, 0, 0, 1920, 1080, 60);
    int video = sceVideoOutOpen(0, 0, 0, 0, 0);
    if (video < 0) {
        return 0;
    }
    sceVideoOutSetFlipRate(video, 0);

    // Open pad so CIRCLE can exit
    OrbisPadConfig *padConfig = scePadGetConf();
    int pad = scePadOpen(0, 0, 0, padConfig);

    // Stay alive for up to 30 seconds, exit on CIRCLE
    // 30 seconds = 30 * 1000000 microseconds
    uint64_t start = sceKernelGetProcessTime();
    while (1) {
        OrbisPadData padData;
        if (pad >= 0 && scePadReadState(pad, &padData) == 0) {
            if (padData.buttons & 0x20) { // CIRCLE
                break;
            }
        }
        if ((sceKernelGetProcessTime() - start) > 30000000) {
            break;
        }
        sceKernelUsleep(16000);
    }

    if (pad >= 0) {
        scePadClose(pad);
    }
    sceVideoOutClose(video);

    // Clean exit through the system, not a bare return
    sceSystemServiceLoadExec("exit", 0);
    return 0;
}
