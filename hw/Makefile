VIVADO          ?= vivado
VIVADO_FLAGS    ?= -mode batch -nolog -nojournal
LOADER          ?= openFPGALoader -b $(BOARD)
LOADER_FLAGS    ?= --enable-quad -f -r --verify
BOARD           ?= nexys_a7_100
BUILD_DIR       := build/vivado
PROJ_DIR        := build/aquila_soc_nexys
TCL_SCRIPT      := build_xc7a100tcsg324-1.tcl
BIT_FILE        := $(BUILD_DIR)/aquila_soc.bit

.PHONY: all build rebuild flash flash-persist clean

all: $(BIT_FILE)

build: $(BIT_FILE)

$(BIT_FILE): $(TCL_SCRIPT)
	$(VIVADO) $(VIVADO_FLAGS) -source $(TCL_SCRIPT)

rebuild: clean $(BIT_FILE)

flash: $(BIT_FILE)
	$(LOADER) $(BIT_FILE)

flash-persist: $(BIT_FILE)
	$(LOADER) $(LOADER_FLAGS) $(BIT_FILE)

clean:
	rm -rf build vivado*.log vivado*.jou .Xil
