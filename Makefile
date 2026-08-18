.DEFAULT_GOAL := help

PYTHON ?= python3
COCOTB_MAKEFILE := $(shell $(PYTHON) -c "import cocotb, pathlib; p = pathlib.Path(cocotb.__file__).parent; print(next(x / 'Makefile.sim' for x in (p / 'makefiles', p / 'share' / 'makefiles') if (x / 'Makefile.sim').is_file()))" 2>/dev/null)

.PHONY: help test lint perf clean check-deps c-model
help:
	@echo "Targets: test (Cocotb + Verilator), lint, c-model, perf, clean"

check-deps:
	@command -v verilator >/dev/null || { echo "Missing Verilator. Ubuntu/Debian: sudo apt install verilator"; exit 1; }
	@$(PYTHON) -c "import cocotb" >/dev/null || { echo "Missing cocotb. Install: python3 -m pip install 'cocotb>=1.8,<2'"; exit 1; }

test: check-deps
	$(MAKE) -C sim test

lint:
	@command -v verilator >/dev/null || { echo "Missing Verilator. Ubuntu/Debian: sudo apt install verilator"; exit 1; }
	verilator --lint-only -Wall -Wno-fatal --top-module rv32i_tb_top \
		rtl/rv32i_pkg.sv rtl/rv32i_alu.sv rtl/rv32i_regfile.sv rtl/rv32i_core.sv tb/dpi_alu_checker.sv tb/rv32i_tb_top.sv

c-model:
	gcc -std=c11 -Wall -Wextra -Werror dpi/alu_ref.c dpi/alu_ref_test.c -o sim/alu_ref_test
	./sim/alu_ref_test

perf:
	$(PYTHON) scripts/perf_experiment.py

clean:
	rm -rf sim/sim_build sim/alu_ref_test sim/results.xml tests/__pycache__ results/performance.csv
