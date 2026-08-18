TOPLEVEL_LANG = verilog
SIM ?= verilator
TOPLEVEL = rv32i_tb_top
MODULE = test_rv32i
export PYTHONPATH := $(CURDIR)/../tests$(if $(PYTHONPATH),:$(PYTHONPATH))
VERILOG_SOURCES = $(CURDIR)/../rtl/rv32i_pkg.sv $(CURDIR)/../rtl/rv32i_alu.sv $(CURDIR)/../rtl/rv32i_regfile.sv $(CURDIR)/../rtl/rv32i_core.sv $(CURDIR)/../tb/dpi_alu_checker.sv $(CURDIR)/../tb/rv32i_tb_top.sv
COMPILE_ARGS += -CFLAGS "-I$(CURDIR)/../dpi" $(CURDIR)/../dpi/alu_ref.c
COCOTB_RESULTS_FILE ?= results.xml

.PHONY: test
test: sim

# Cocotb 1.x distributions have used both ``makefiles`` and
# ``share/makefiles`` as the package-relative location.
include $(shell python3 -c 'import cocotb, pathlib; p = pathlib.Path(cocotb.__file__).parent; print(next(x / "Makefile.sim" for x in (p / "makefiles", p / "share" / "makefiles") if (x / "Makefile.sim").is_file()))')
