#include <proto/exec.h>
#include <hardware/custom.h>
#include "gcc8_c_support.h"
#include "Prt2Player.h"

__attribute__((noinline)) void pnkWaitVbl()
{
	while (1){ULONG vpos=*(volatile ULONG*)0xDFF004;vpos&=0x1ff00;if (vpos!=(311<<8))break;}
	while (1){ULONG vpos=*(volatile ULONG*)0xDFF004;vpos&=0x1ff00;if (vpos==(311<<8))break;}
}

struct ExecBase* SysBase;

INCBIN(PrtBinPlayer, "Prt2Player.bin")   
INCBIN(PrtData, "music.bin")                                 

struct ExecBase *SysBase;
volatile struct Custom *hw;  
void pnkInit()
{
	unsigned long taskAddr = 4UL;
	__asm__("" : "+r"(taskAddr));
	SysBase=*(struct ExecBase **)taskAddr; 
	hw=(struct Custom*)0xdff000;  
}


int main()
{
	pnkInit();
	Disable();
	
	//init player once
	C_prtInit(PrtBinPlayer);

	//if you need to know the size of the samples that get generated
	//unsigned long chipramBytes = C_PrtStackSynthGetChipramSize(PrtBinPlayer, (void*)PrtData);
	//(void)chipramBytes;

	//generate samples in chipmem. 128kb will always be enough
	static char samplesOut[128 * 1024] __attribute__((section(".MEMF_CHIP")));
	char* songStart = C_PrtStackSynthGenerateSamples(PrtBinPlayer, samplesOut, (void*)PrtData);

	//set song+samples
	C_prtPackPlayInit(PrtBinPlayer, samplesOut, songStart);

	//set subsong (usually 0)
	C_prtPackSetSong(PrtBinPlayer, 0);

	while (1)
	{
		pnkWaitVbl();
		C_prtPackPlayTick(PrtBinPlayer);
	}
}
