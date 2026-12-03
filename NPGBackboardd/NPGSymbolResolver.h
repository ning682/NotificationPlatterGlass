
#import <Foundation/Foundation.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

bool NPGSymResolverInit(void);

void *NPGSymResolveExported(const char *symbolName);

void *NPGSymScanText(const uint8_t *pattern, const char *mask,
                    size_t patternLen);

void *NPGSymDecodeAdrpAdd(void *adrpInstrAddr);
void *NPGSymDecodeAdrpLdr(void *adrpInstrAddr);

void *LGResolve_CAInternAtomWithCString(void);
void *LGResolve_AddFilter(void);
void *LGResolve_StopEncoders(void);
void **LGResolve_FilterTableSlot(void);
void **LGResolve_GaussianCtxSlot(void);

ptrdiff_t LGResolve_MetalCmdBufOffset(void);

int LGResolve_RenderVtableSlot(void *const *vtable, int maxSlots);
int LGResolve_EdgeInfoVtableSlot(void *const *vtable, int maxSlots);

void NPGSymResolverSaveCache(void);

bool NPGSymAddressInQuartzCoreImage(void *addr);

void *NPGSymMakeCallable(void *codeAddr);
void *NPGSymStripCode(void *codeAddr);
void *NPGSymStripData(void *dataAddr);

#ifdef __cplusplus
}
#endif
