RISCV_TOOLS ?= $(BSG_MANYCORE_DIR)/software/riscv-tools
SYSROOT ?= $(RISCV_TOOLS)/riscv-install/riscv32-unknown-elf-dramfs

RISCV_CC = $(RISCV_CLANG)
RISCV_CXX = $(RISCV_CLANGXX)
RISCV_LLVM_PATH = $(RISCV_TOOLS)/riscv-install
RISCV_LLVM_RUNTIME ?= $(if $(HB_RISCV_RUNTIME),$(HB_RISCV_RUNTIME),libgcc)
RISCV_LLVM_CORE ?= $(if $(HB_RISCV_CORE),$(HB_RISCV_CORE),hb-rv32-dual)
RISCV_LLVM_EXTRA_CLANG_CCPPFLAGS ?=
RISCV_LLVM_EXTRA_LDFLAGS ?=
RISCV_LLVM_EXTRA_LLC_FLAGS ?=
RISCV_LIBGCC_ARCHIVE := $(firstword $(wildcard $(RISCV_LLVM_PATH)/lib/gcc/riscv32-unknown-elf-dramfs/*/libgcc.a))
RISCV_LIBGCC_DIR := $(patsubst %/,%,$(dir $(RISCV_LIBGCC_ARCHIVE)))

ifeq ($(RISCV_LLVM_CORE),hb-rv32)
RISCV_LLVM_SCHED_FLAG := -hb32sched
else ifeq ($(RISCV_LLVM_CORE),hb-rv32-dual)
RISCV_LLVM_SCHED_FLAG := -hb32-dual-sched
else
$(error RISCV_LLVM_CORE must be hb-rv32 or hb-rv32-dual)
endif

RISCV_LLVM_CLANG_CCPPFLAGS := --target=riscv32-unknown-elf -mcpu=$(RISCV_LLVM_CORE) -mtune=$(RISCV_LLVM_CORE) -mabi=ilp32f $(RISCV_LLVM_EXTRA_CLANG_CCPPFLAGS)
RISCV_CLANG_CFLAGS = --sysroot=$(SYSROOT)
RISCV_CLANG_CXXFLAGS = --sysroot=$(SYSROOT) -fno-exceptions -fno-rtti

RISCV_LD = $(_RISCV_CLANG) --target=riscv32-unknown-elf --sysroot=$(SYSROOT) -fuse-ld=lld -rtlib=$(RISCV_LLVM_RUNTIME) -unwindlib=none
RISCV_LDFLAGS += -L$(SYSROOT)/lib $(RISCV_LLVM_EXTRA_LDFLAGS)
ifeq ($(RISCV_LLVM_RUNTIME),compiler-rt)
RISCV_LDFLAGS += -L$(RISCV_TOOLS)/riscv-install/lib/linux -lclang_rt.builtins-riscv32
else ifeq ($(RISCV_LLVM_RUNTIME),libgcc)
ifndef RISCV_LIBGCC_ARCHIVE
$(error Unable to find libgcc.a under $(RISCV_LLVM_PATH)/lib/gcc/riscv32-unknown-elf-dramfs)
endif
RISCV_LDFLAGS += -L$(RISCV_LIBGCC_DIR)
else
$(error RISCV_LLVM_RUNTIME must be libgcc or compiler-rt)
endif
RISCV_LLVM_LLC_FLAGS_OVERRIDE := -mtriple=riscv32 -mcpu=$(RISCV_LLVM_CORE) $(RISCV_LLVM_SCHED_FLAG) -O2 $(RISCV_LLVM_EXTRA_LLC_FLAGS)

RISCV_OBJDUMP = $(RISCV_TOOLS)/riscv-install/bin/llvm-objdump
