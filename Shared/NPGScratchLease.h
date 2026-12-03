#pragma once
#include <stdint.h>

// The renderer holds its pool lock whenever this state is inspected or changed.
// Only a tracked texture may be reused by successive encoders in one buffer.
struct NPGScratchLease {
    uintptr_t owner = 0;
    bool encoding = false;

    bool availableTo(uintptr_t buffer) const {
        return buffer && !encoding && (!owner || owner == buffer);
    }

    bool begin(uintptr_t buffer) {
        if (!availableTo(buffer)) return false;
        owner = buffer;
        encoding = true;
        return true;
    }

    void endEncoding(uintptr_t buffer) {
        if (owner == buffer) encoding = false;
    }

    void complete(uintptr_t buffer) {
        if (owner == buffer) {
            encoding = false;
            owner = 0;
        }
    }
};
