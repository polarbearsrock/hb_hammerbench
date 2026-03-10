# Shared parsing for optional LLVM build knobs.
HB_RISCV_TOOLCHAIN ?= $(if $(toolchain),$(toolchain),gcc)
HB_RISCV_RUNTIME ?= $(if $(runtime),$(runtime),libgcc)
HB_RISCV_CORE ?= $(if $(core),$(core),hb-rv32-dual)

ifeq ($(HB_RISCV_TOOLCHAIN),llvm)
ifneq ($(filter $(HB_RISCV_RUNTIME),libgcc compiler-rt),$(HB_RISCV_RUNTIME))
$(error HB_RISCV_RUNTIME must be libgcc or compiler-rt)
endif
ifneq ($(filter $(HB_RISCV_CORE),hb-rv32 hb-rv32-dual),$(HB_RISCV_CORE))
$(error HB_RISCV_CORE must be hb-rv32 or hb-rv32-dual)
endif
-include $(APP_PATH)/llvm-rv32.mk
else ifneq ($(HB_RISCV_TOOLCHAIN),gcc)
$(error HB_RISCV_TOOLCHAIN must be gcc or llvm)
endif
