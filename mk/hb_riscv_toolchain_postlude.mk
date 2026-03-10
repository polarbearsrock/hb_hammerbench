ifeq ($(HB_RISCV_TOOLCHAIN),llvm)
RISCV_CLANG_CCPPFLAGS := $(filter-out --target=% -mtune=% -mcpu=% -mabi=%,$(RISCV_CLANG_CCPPFLAGS)) $(RISCV_LLVM_CLANG_CCPPFLAGS)
ifeq ($(HB_RISCV_RUNTIME),compiler-rt)
RISCV_LDFLAGS := $(filter-out -lgcc,$(RISCV_LDFLAGS))
endif
RISCV_LLVM_LLC_FLAGS := $(RISCV_LLVM_LLC_FLAGS_OVERRIDE)
endif
