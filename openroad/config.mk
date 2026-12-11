export DESIGN_NAME = cutoff_selector
export PLATFORM = nangate45

SELECTOR_DIR := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
export VERILOG_FILES = $(SELECTOR_DIR)/cutoff_selector.v
export SDC_FILE = $(SELECTOR_DIR)/constraint.sdc
export DIE_AREA = 0 0 60 60
export CORE_AREA = 5 5 55 55
export PLACE_DENSITY = 0.25
export TNS_END_PERCENT = 100
