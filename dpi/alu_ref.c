#include "alu_ref.h"
/* Kept deliberately independent of SV: C integer semantics are normalized to RV32. */
uint32_t alu_reference(int op, uint32_t a, uint32_t b) {
  switch (op) {
    case 0: return a + b; case 1: return a - b; case 2: return a << (b & 31);
    case 3: return (int32_t)a < (int32_t)b; case 4: return a < b; case 5: return a ^ b;
    case 6: return a >> (b & 31); case 7: return (uint32_t)((int32_t)a >> (b & 31));
    case 8: return a | b; case 9: return a & b; default: return 0;
  }
}
/* DPI uses 32-bit signed int containers; bit patterns are preserved by casts. */
#ifdef __cplusplus
extern "C"
#endif
int dpi_alu_ref(int op, int a, int b) { return (int)alu_reference(op, (uint32_t)a, (uint32_t)b); }
