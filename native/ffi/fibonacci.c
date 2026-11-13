#include "fibonacci.h"

uint64_t fib(int n) {
  if (n <= 0) return 0;
  uint64_t prev = 0;
  uint64_t curr = 1;
  for (int i = 1; i < n; ++i) {
    uint64_t next = prev + curr;
    prev = curr;
    curr = next;
  }
  return curr;
}
