# Adapted for Aalu from the Tiny Tapeout IHP template (ttihp27a).
SIM ?= icarus
TOPLEVEL_LANG = verilog
SRC_DIR := $(abspath ../src)
PROJECT_SOURCES := aalu_clkdiv.v aalu_core.v aalu_edge.v aalu_engine.v aalu_fifo.v aalu_imem.v aalu_irq.v aalu_pinmap.v aalu_pinmux.v aalu_regfile.v aalu_spi.v aalu_toolkit.v tt_um_aalu.v
COCOTB_TOPLEVEL = tb
TT_SEED ?= 42
export TT_SEED
export PYTHONPATH := $(abspath ../verification):$(PYTHONPATH)
ifeq ($(GATES),yes)
SIM_BUILD = sim_build/gl
COCOTB_TEST_MODULES = test_gate
PDK ?= ihp-sg13cmos5l
PDK_CELL_PREFIX := $(patsubst ihp-%,%,$(PDK))
PDK_LIBS_REF := $(PDK_ROOT)/$(PDK)/libs.ref
CELL_DIR := $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_stdcell/verilog
IO_DIR := $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_io/verilog
COMPILE_ARGS += -DGL_TEST -DFUNCTIONAL -DSIM
VERILOG_SOURCES := $(IO_DIR)/$(PDK_CELL_PREFIX)_io.v $(wildcard $(CELL_DIR)/$(PDK_CELL_PREFIX)_udp.v) $(CELL_DIR)/$(PDK_CELL_PREFIX)_stdcell.v $(CURDIR)/gate_level_netlist.v
else
SIM_BUILD = sim_build/rtl
COCOTB_TEST_MODULES = test_tt_wrapper
VERILOG_SOURCES := $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))
endif
VERILOG_SOURCES := $(CURDIR)/tb.v $(VERILOG_SOURCES)
COMPILE_ARGS += -I$(SRC_DIR)
include $(shell cocotb-config --makefiles)/Makefile.sim
