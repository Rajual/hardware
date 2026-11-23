/// Fibonacci iterativo en Dart puro, equivalente a `fib` de
/// `lib/features/ffi/platform/native/fibonacci.c` (Req. 11.6). Válido para `n` en [0, 90].
int fibDart(int n) {
  if (n <= 0) return 0;
  var prev = 0;
  var curr = 1;
  for (var i = 1; i < n; i++) {
    final next = prev + curr;
    prev = curr;
    curr = next;
  }
  return curr;
}
