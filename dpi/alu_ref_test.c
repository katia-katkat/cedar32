#include <assert.h>
#include <stdio.h>
#include "alu_ref.h"
int main(void) {
  assert(alu_reference(0, 0xffffffffu, 1) == 0); assert(alu_reference(3, 0xffffffffu, 0) == 1);
  assert(alu_reference(7, 0x80000000u, 31) == 0xffffffffu); assert(alu_reference(2, 1, 32) == 1);
  puts("C ALU reference self-test: PASS"); return 0;
}
