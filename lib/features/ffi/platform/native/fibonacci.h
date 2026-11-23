#ifndef HARDWARE_FFI_FIBONACCI_H_
#define HARDWARE_FFI_FIBONACCI_H_

#include <stdint.h>

#if defined(_WIN32)
#define FIB_EXPORT __declspec(dllexport)
#else
#define FIB_EXPORT __attribute__((visibility("default"))) __attribute__((used))
#endif

#ifdef __cplusplus
extern "C" {
#endif

/// n-ésimo número de Fibonacci, iterativo. fib(0)=0, fib(1)=1.
/// Válido para n en [0, 90] (fib(90) cabe en uint64_t). Para n < 0 devuelve 0
/// y para n > 93 el resultado se desborda (módulo 2^64).
FIB_EXPORT uint64_t fib(int n);

#ifdef __cplusplus
}
#endif

#endif  // HARDWARE_FFI_FIBONACCI_H_
