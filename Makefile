VERILATOR ?= verilator
VFLAGS = --binary --timing -O3 \
	--Wno-fatal -Wno-BLKSEQ -Wno-WIDTH -Wno-LATCH -Wno-CASEINCOMPLETE \
	--Wno-PINMISSING -Wno-PINCONNECTEMPTY -Wno-UNOPTFLAT -Wno-IMPLICIT \
	--Wno-INITIALDLY -Wno-MULTIDRIVEN -Wno-WIDTHTRUNC -Wno-WIDTHEXPAND -Wno-CASEX

CT_FILE ?= sim/tests/test2.memh
KEY ?= 000018
MAX_CYCLES ?= 50000000

ifeq ($(TRACE),1)
	VFLAGS += --trace
	BUILD_DIR = build/trace
	TRACE_ARG = +VCD=build/$(1).vcd
else
	BUILD_DIR = build
	TRACE_ARG =
endif

TASK1_SRCS = sim/tb_task1.sv sim/mem_models.sv task1/task1.sv task1/init.sv
TASK2_SRCS = sim/tb_task2.sv sim/mem_models.sv task2/task2.sv task2/init.sv task2/ksa.sv
TASK3_SRCS = sim/tb_task3.sv sim/mem_models.sv task3/arc4.sv task3/init.sv task3/ksa.sv task3/prga.sv
TASK4_SRCS = sim/tb_task4.sv sim/mem_models.sv task4/task4.sv task4/crack.sv task4/arc4.sv task4/init.sv task4/ksa.sv task4/prga.sv task4/segger7.sv
TASK5_SRCS = sim/tb_task5.sv sim/mem_models.sv task5/task5.sv task5/doublecrack.sv task5/crack1.sv task5/crack2.sv task5/arc4.sv task5/arc4_2.sv task5/init.sv task5/ksa.sv task5/prga.sv task5/segger7.sv

.PHONY: all task1 task2 task3 task4 task5 build-task1 build-task2 build-task3 build-task4 build-task5 test clean

all: test

$(BUILD_DIR)/task1/Vtb_task1: $(TASK1_SRCS)
	@mkdir -p $(BUILD_DIR)/task1
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD_DIR)/task1 --top-module tb_task1 $(TASK1_SRCS)

$(BUILD_DIR)/task2/Vtb_task2: $(TASK2_SRCS)
	@mkdir -p $(BUILD_DIR)/task2
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD_DIR)/task2 --top-module tb_task2 $(TASK2_SRCS)

$(BUILD_DIR)/task3/Vtb_task3: $(TASK3_SRCS)
	@mkdir -p $(BUILD_DIR)/task3
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD_DIR)/task3 --top-module tb_task3 $(TASK3_SRCS)

$(BUILD_DIR)/task4/Vtb_task4: $(TASK4_SRCS)
	@mkdir -p $(BUILD_DIR)/task4
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD_DIR)/task4 --top-module tb_task4 $(TASK4_SRCS)

$(BUILD_DIR)/task5/Vtb_task5: $(TASK5_SRCS)
	@mkdir -p $(BUILD_DIR)/task5
	$(VERILATOR) $(VFLAGS) --Mdir $(BUILD_DIR)/task5 --top-module tb_task5 $(TASK5_SRCS)

build-task1: $(BUILD_DIR)/task1/Vtb_task1
build-task2: $(BUILD_DIR)/task2/Vtb_task2
build-task3: $(BUILD_DIR)/task3/Vtb_task3
build-task4: $(BUILD_DIR)/task4/Vtb_task4
build-task5: $(BUILD_DIR)/task5/Vtb_task5

task1: $(BUILD_DIR)/task1/Vtb_task1
	@mkdir -p build
	./$(BUILD_DIR)/task1/Vtb_task1 $(call TRACE_ARG,task1)

task2: $(BUILD_DIR)/task2/Vtb_task2
	@mkdir -p build
	./$(BUILD_DIR)/task2/Vtb_task2 $(call TRACE_ARG,task2)

task3: $(BUILD_DIR)/task3/Vtb_task3
	@mkdir -p build
	./$(BUILD_DIR)/task3/Vtb_task3 +CT_FILE=$(CT_FILE) +KEY=$(KEY) $(call TRACE_ARG,task3)

task4: $(BUILD_DIR)/task4/Vtb_task4
	@mkdir -p build
	./$(BUILD_DIR)/task4/Vtb_task4 +CT_FILE=$(CT_FILE) +MAX_CYCLES=$(MAX_CYCLES) $(call TRACE_ARG,task4)

task5: $(BUILD_DIR)/task5/Vtb_task5
	@mkdir -p build
	./$(BUILD_DIR)/task5/Vtb_task5 +CT_FILE=$(CT_FILE) +MAX_CYCLES=$(MAX_CYCLES) $(call TRACE_ARG,task5)

test: build-task1 build-task2 build-task3 build-task4 build-task5
	@echo "=== Running Task 1 (S initialization) ==="
	./$(BUILD_DIR)/task1/Vtb_task1
	@echo "=== Running Task 2 (KSA) ==="
	./$(BUILD_DIR)/task2/Vtb_task2
	@echo "=== Running Task 3 (ARC4 decrypt test1, key=1E4600) ==="
	./$(BUILD_DIR)/task3/Vtb_task3 +CT_FILE=sim/tests/test1.memh +KEY=1E4600
	@echo "=== Running Task 3 (ARC4 decrypt test2, key=000018) ==="
	./$(BUILD_DIR)/task3/Vtb_task3 +CT_FILE=sim/tests/test2.memh +KEY=000018
	@echo "=== Running Task 4 (Single-core crack test2) ==="
	./$(BUILD_DIR)/task4/Vtb_task4 +CT_FILE=sim/tests/test2.memh
	@echo "=== Running Task 4 (Single-core crack small1) ==="
	./$(BUILD_DIR)/task4/Vtb_task4 +CT_FILE=sim/tests/small1.memh
	@echo "=== Running Task 5 (Dual-core parallel crack test2) ==="
	./$(BUILD_DIR)/task5/Vtb_task5 +CT_FILE=sim/tests/test2.memh
	@echo "=== Running Task 5 (Dual-core parallel crack small2) ==="
	./$(BUILD_DIR)/task5/Vtb_task5 +CT_FILE=sim/tests/small2.memh

clean:
	rm -rf build/
