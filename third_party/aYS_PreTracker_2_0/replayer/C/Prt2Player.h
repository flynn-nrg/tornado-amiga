#ifndef C_PRTPLAYER_H
#define C_PRTPLAYER_H

typedef struct
{
	unsigned char  *ac_ptr; // ptr to start of waveform data
	unsigned short  ac_len;	// length of waveform in words 
	unsigned short  ac_per;	// sample period
	unsigned short  ac_vol;	// volume
	unsigned short  ac_dat;	// sample pair
	unsigned short  repeat;	// not used in hardware, but for our replayer data
	unsigned short  pad;	// just there to have the same layout as hardware
}PrtAudChannel;

static inline void C_prtInit(const void* player) { unsigned long off = ((const unsigned int*)player)[5]; if(off) ((void (*)(void))((const unsigned char*)player + off))(); }
static inline void* C_PrtStackSynthGenerateSamples(const void* player, char* sampleOutBuffer, char* stackSynthCommands) { return ((void* (*)(char*, char*))((const unsigned char*)player + ((const unsigned int*)player)[8]))(sampleOutBuffer, stackSynthCommands); }
static inline unsigned short* C_PrtStackSynthGetProgressAddr(const void* player) { return ((unsigned short* (*)())((const unsigned char*)player + ((const unsigned int*)player)[9]))(); }
static inline unsigned int C_PrtStackSynthGetChipramSize(const void* player, char* stackSynthCommands) { return ((unsigned int (*)(char*))((const unsigned char*)player + ((const unsigned int*)player)[10]))(stackSynthCommands); }
static inline void C_prtPackPlayInit(const void* player, const void* chipmem, const void *datastream) { ((void (*)(const void*, const void *))((const unsigned char*)player + ((const unsigned int*)player)[11]))(chipmem, datastream); }
static inline void C_prtPackSetSong(const void* player, unsigned short songNum) { ((void (*)(unsigned short))((const unsigned char*)player + ((const unsigned int*)player)[12]))(songNum); }
static inline void C_prtPackPlaySfx(const void* player, unsigned short sfxNum) { ((void (*)(unsigned short))((const unsigned char*)player + ((const unsigned int*)player)[13]))(sfxNum); }
static inline void C_prtPackPlayTick(const void* player) { ((void (*)())((const unsigned char*)player + ((const unsigned int*)player)[14]))(); }
static inline void C_prtPackPlayStop(const void* player) { ((void (*)())((const unsigned char*)player + ((const unsigned int*)player)[15]))(); }
static inline unsigned char C_prtPackPlayGetRestart(const void* player) { return ((unsigned char (*)())((const unsigned char*)player + ((const unsigned int*)player)[16]))(); }
static inline PrtAudChannel* C_prtPackPlayGetChannel(const void* player, unsigned short channel) { return ((PrtAudChannel* (*)(unsigned short))((const unsigned char*)player + ((const unsigned int*)player)[17]))(channel); }

#endif
