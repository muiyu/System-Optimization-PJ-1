// Polynomial hash of records [payload byte, 0, 0], modulo 2^64.
// STAGED models independently emitted operations in a code generator.
#include <stdint.h>
static uint8_t payload[65536];

static inline uint64_t zero_byte(uint64_t x) {
#ifdef STAGED
  __asm__("imul $131,%0,%0" : "+r"(x) : : "cc");
  return x;
#else
  return x * 131;
#endif
}

__attribute__((noinline)) uint64_t kernel(uint64_t x, uint64_t n) {
  for (uint64_t i = 0; i < n; ++i) {
    x = x * 131 + payload[(uint16_t)i];
    x = zero_byte(zero_byte(x));
  }
  return x;
}

#include "timing.h"
int main(int argc, char **argv) {
  for (unsigned i = 0; i < sizeof(payload); ++i)
    payload[i] = (i * 71u) ^ (i >> 5);
  if (argc > 1) return measure(argv[1], UINT64_C(0x945628eff2aabb01));
  uint64_t digest = 0;
  for (uint64_t i = 0; i < 100011; ++i) {
    uint64_t n = i % 97, seed = i * UINT64_C(0x9e3779b97f4a7c15);
    if (i == 100010) n = 150000;
    uint64_t ref = seed;
    for (uint64_t j = 0; j < n; ++j)
      ref = (ref * 131 + payload[(uint16_t)j]) * 17161;
    uint64_t result = kernel(seed, n);
    if (ref != result) return 1;
    digest = digest * 31 + result;
  }
  printf("PASS 100011 %016" PRIx64 "\n", digest);
  return 0;
}
