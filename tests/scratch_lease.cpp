#include "../Shared/NPGScratchLease.h"
#include <cassert>
#include <cstdio>

int main() {
    NPGScratchLease lease{};
    constexpr uintptr_t first = 1, second = 2;
    assert(!lease.begin(0));
    assert(lease.begin(first));
    assert(lease.owner == first && lease.encoding);
    assert(!lease.begin(first));
    assert(!lease.begin(second));
    lease.endEncoding(second);
    lease.complete(second);
    assert(lease.owner == first && lease.encoding);
    lease.endEncoding(first);
    assert(!lease.encoding && lease.owner == first);
    assert(!lease.begin(second));
    // Sequential encoders in one tracked command buffer share its lease.
    assert(lease.begin(first));
    lease.endEncoding(first);
    assert(!lease.begin(second));
    lease.complete(first);
    assert(!lease.owner && !lease.encoding);
    assert(lease.begin(second));
    // A failed first enqueue returns the lease without waiting for the GPU.
    lease.complete(second);
    assert(!lease.owner && !lease.encoding);
    for (uintptr_t owner = 1; owner <= 10000; ++owner) {
        assert(lease.begin(owner));
        assert(!lease.availableTo(owner + 1));
        lease.endEncoding(owner);
        assert(lease.availableTo(owner));
        assert(!lease.availableTo(owner + 1));
        lease.complete(owner + 1);
        assert(lease.owner == owner);
        lease.complete(owner);
        assert(!lease.owner && !lease.encoding);
    }
    std::puts("scratch lease tests passed");
}
