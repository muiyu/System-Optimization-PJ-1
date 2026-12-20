#include "timing.h"

static uint64_t step(uint64_t x) {
  const uint64_t k = 0x12345;
  switch (CASE) {
  case 1: return x * -91 + k;
  case 2: return (uint32_t)(x * 262147) ^ k;
  case 3: return x * 3553 + k;
  case 4: {
    int64_t y = (int64_t)(x * -7), z;
    int overflow = __builtin_mul_overflow(y, (int64_t)13, &z);
    return (uint64_t)z + overflow;
  }
  case 5: return x * UINT64_C(4295229443) ^ k;
  case 6: return x * 18;
  case 7: return (uint32_t)(x * 3) * UINT64_C(5) + k;
  case 8: return (x * 3 ^ k) * 5 + k;
  case 9: return k * 6;
  case 10: return x * -128 + (x * -128 == 0);
  case 11: case 12: case 13: case 18: return x + k;
  case 14: return x + 1 + k;
  case 15: return (x & 1) ? x + k : x - k;
  case 16: return (uint8_t)x == 7 ? x + k : x - k;
  case 17: return (uint32_t)x == 7 ? x + k : x - k;
  default: abort();
  }
}

int main(int argc, char **argv) {
  uint64_t seed = UINT64_C(0x945628eff2aabb01);
  if (argc == 1) {
    const uint64_t edges[] = {0, 1, -1, INT32_MIN, INT32_MAX, UINT32_MAX,
                              INT64_MIN, INT64_MAX, INT64_MAX / 13, -128, 127};
    uint64_t digest = 0;
    for (unsigned i = 0; i < 100011; i++) {
      seed ^= seed << 13;
      seed ^= seed >> 7;
      seed ^= seed << 17;
      uint64_t x = i < 11 ? edges[i] : seed, expected = x;
      unsigned n = 1 + i % 19;
      for (unsigned j = 0; j < n; ++j) expected = step(expected);
      uint64_t got = kernel(x, n);
      if (got != expected) {
        fprintf(stderr, "case %d input=%" PRIx64 " n=%u got=%" PRIx64
                " expected=%" PRIx64 "\n", CASE, x, n, got, expected);
        return 1;
      }
      digest = digest * 31 + got;
    }
    printf("PASS 100011 %016" PRIx64 "\n", digest);
    return 0;
  }
  return measure(argv[1], seed);
}
