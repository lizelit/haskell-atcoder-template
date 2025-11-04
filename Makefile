.PHONY: build run clean new init submit

build:
	cabal build all

run-%:
	cabal run $* < input/$*.txt

test-%:
	@echo "Testing $*..."
	@cabal run $* < input/$*.txt > output/$*.txt
	@diff -u expected/$*.txt output/$*.txt && echo "✓ Test passed" || echo "✗ Test failed"

new:
	@read -p "Problem name (a-f): " name; \
	cp problems/template.hs problems/$$name.hs; \
	mkdir -p input expected output; \
	touch input/$$name.txt; \
	echo "Created problems/$$name.hs"


submit-%:
	@echo "{-# LANGUAGE TypeApplications #-}" > /tmp/submit_$*.hs
	@echo "{-# LANGUAGE BangPatterns #-}" >> /tmp/submit_$*.hs
	@echo "" >> /tmp/submit_$*.hs
	@echo "-- Imports" >> /tmp/submit_$*.hs
	@awk '/^import/{print}' src/AtCoder/IO.hs >> /tmp/submit_$*.hs
	@awk '/^import/{print}' src/AtCoder/Util.hs >> /tmp/submit_$*.hs
	@grep "^import" problems/$*.hs | grep -v "AtCoder" >> /tmp/submit_$*.hs
	@echo "" >> /tmp/submit_$*.hs
	@echo "-- IO Functions" >> /tmp/submit_$*.hs
	@awk '/^import/,0' src/AtCoder/IO.hs | grep -v "^import" >> /tmp/submit_$*.hs
	@echo "" >> /tmp/submit_$*.hs
	@echo "-- Utility Functions" >> /tmp/submit_$*.hs
	@awk '/^import/,0' src/AtCoder/Util.hs | grep -v "^import" >> /tmp/submit_$*.hs
	@echo "" >> /tmp/submit_$*.hs
	@echo "-- Main" >> /tmp/submit_$*.hs
	@grep -v "^import" problems/$*.hs | tail -n +1 >> /tmp/submit_$*.hs
	@cat /tmp/submit_$*.hs | pbcopy && echo "✓ Copied $*.hs (with libraries) to clipboard"


clean:
	cabal clean
	rm -rf output/*.txt

init:
	mkdir -p src/AtCoder problems input expected output
	@echo "Project structure created!"
