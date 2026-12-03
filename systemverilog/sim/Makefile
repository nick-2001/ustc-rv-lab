# RV32I 骨架仿真。在本目录执行 make sim，总线自检是 make axi。
ROOT     := $(abspath ..)
FILELIST := filelist.f

# UNUSEDSIGNAL / UNUSEDPARAM：译码控制、ALU 与冒险尚未接上。
VERILATOR ?= verilator
VFLAGS := --timing --timescale 1ns/1ps -Wall \
          -Wno-UNUSEDSIGNAL -Wno-UNUSEDPARAM \
          -f $(FILELIST)

.PHONY: sim axi lint clean

sim:
	$(VERILATOR) --binary -j 0 $(VFLAGS) --top-module tb_soc -Mdir obj_dir -o simv
	./obj_dir/simv

axi:
	$(VERILATOR) --binary -j 0 $(VFLAGS) --top-module tb_axi -Mdir obj_dir_axi -o simv
	./obj_dir_axi/simv

lint:
	$(VERILATOR) --lint-only $(VFLAGS) --top-module tb_soc -Mdir obj_dir

clean:
	rm -rf obj_dir obj_dir_axi *.vcd *.fst
