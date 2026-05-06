# Convenience targets for running the Opteryx external-engine slt suite.
#
# Override OPTERYX_HOME if your opteryx-core checkout lives elsewhere:
#   make opteryx-tests OPTERYX_HOME=/path/to/opteryx-core

OPTERYX_HOME ?= $(abspath ../opteryx-core)
SQLLOGICTEST ?= ./target/release/sqllogictest
DRIVER       := examples/opteryx/opteryx_driver.py
SLT_GLOB     ?= examples/opteryx/**/*.slt
JOBS         ?= 1

OPTERYX_ENV  := OPTERYX_HOME=$(OPTERYX_HOME) PYTHONPATH=$(OPTERYX_HOME)

.PHONY: help opteryx-tests opteryx-tests-results opteryx-tests-run-only opteryx-build

help:
	@echo "Opteryx slt suite targets:"
	@echo "  make opteryx-tests             — run the full Opteryx slt suite"
	@echo "  make opteryx-tests-results     — run only result-checking tests"
	@echo "  make opteryx-tests-run-only    — run only the run-only suite"
	@echo "  make opteryx-build             — (re)build sqllogictest-bin in release mode"
	@echo ""
	@echo "Variables:"
	@echo "  OPTERYX_HOME=$(OPTERYX_HOME)"
	@echo "  JOBS=$(JOBS) (use -j N for parallel runs)"

$(SQLLOGICTEST):
	cargo build --release -p sqllogictest-bin

opteryx-build:
	cargo build --release -p sqllogictest-bin

opteryx-tests: $(SQLLOGICTEST)
	$(OPTERYX_ENV) $(SQLLOGICTEST) \
	    --engine external \
	    --external-engine-command-template "python3 $(DRIVER)" \
	    -j $(JOBS) \
	    '$(SLT_GLOB)'

opteryx-tests-results: SLT_GLOB := examples/opteryx/tests/results/*.slt
opteryx-tests-results: opteryx-tests

opteryx-tests-run-only: SLT_GLOB := examples/opteryx/tests/run_only/*.slt
opteryx-tests-run-only: opteryx-tests
