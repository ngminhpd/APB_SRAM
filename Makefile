.PHONY: sim lint wave clean

sim:
	bash scripts/run_sim.sh

lint:
	bash scripts/run_lint.sh

wave:
	gtkwave build/apb_sram.vcd

clean:
	rm -rf build
