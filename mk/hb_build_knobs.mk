TOOLCHAIN ?= gcc
RUNTIME ?= libgcc
CORE ?= hb-rv32-dual

define HB_EMIT_BUILD_KNOBS
	@echo toolchain = $(TOOLCHAIN) >> $@
	@echo runtime = $(RUNTIME) >> $@
	@echo core = $(CORE) >> $@
endef
