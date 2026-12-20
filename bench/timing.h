#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

extern uint64_t kernel(uint64_t, uint64_t);

static uint64_t ns(clockid_t clock) {
  struct timespec t;
  if (clock_gettime(clock, &t)) abort();
  return (uint64_t)t.tv_sec * 1000000000 + t.tv_nsec;
}

static int measure(const char *arg, uint64_t seed) {
  uint64_t n = strtoull(arg, NULL, 10);
  if (!n) return 2;
  uint64_t wall = ns(CLOCK_MONOTONIC_RAW), cpu = ns(CLOCK_PROCESS_CPUTIME_ID);
  uint64_t result = kernel(seed, n);
  cpu = ns(CLOCK_PROCESS_CPUTIME_ID) - cpu;
  wall = ns(CLOCK_MONOTONIC_RAW) - wall;
  printf("%" PRIu64 " %" PRIu64 " %016" PRIx64 "\n", cpu, wall, result);
  return 0;
}
