include parameters.mk
include app_path.mk
HB_HAMMERBENCH_PATH:=$(shell git rev-parse --show-toplevel)
override BSG_MACHINE_PATH = $(REPLICANT_PATH)/machines/pod_X1Y1_ruche_X4Y2_hbm_one_pseudo_channel
include $(HB_HAMMERBENCH_PATH)/mk/environment.mk

# Optional override for LLVM toolchain settings.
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


###############################################################################
# Host code compilation flags and flow
###############################################################################
# import parameters and APP_PATH

# Tile Group Dimensions
TILE_GROUP_DIM_X ?= 4
TILE_GROUP_DIM_Y ?= 2

vpath %.c   $(APP_PATH)
vpath %.cpp $(APP_PATH)

# TEST_SOURCES is a list of source files that need to be compiled
TEST_SOURCES = main.cpp

DEFINES += -D_XOPEN_SOURCE=500 -D_BSD_SOURCE -D_DEFAULT_SOURCE
DEFINES += -DSIZE=$(vector-size)
CDEFINES += -Dbsg_tiles_X=$(TILE_GROUP_DIM_X) -Dbsg_tiles_Y=$(TILE_GROUP_DIM_Y)
CDEFINES += -DCACHE_LINE_WORDS=$(BSG_MACHINE_VCACHE_LINE_WORDS)
CXXDEFINES +=

FLAGS     = -g -Wall -Wno-unused-function -Wno-unused-variable
CFLAGS   += -std=c99 $(FLAGS)
CXXFLAGS += -std=c++11 $(FLAGS)
# compilation.mk defines rules for compilation of C/C++
include $(EXAMPLES_PATH)/compilation.mk

###############################################################################
# Host code link flags and flow
###############################################################################

LDFLAGS +=

# link.mk defines rules for linking of the final execution binary.
include $(EXAMPLES_PATH)/link.mk

###############################################################################
# Device code compilation flow
###############################################################################

# BSG_MANYCORE_KERNELS is a list of manycore executables that should
# be built before executing.

RISCV_CCPPFLAGS += -O3 -std=c++14
RISCV_CCPPFLAGS += -Dbsg_tiles_X=$(TILE_GROUP_DIM_X)
RISCV_CCPPFLAGS += -Dbsg_tiles_Y=$(TILE_GROUP_DIM_Y)
RISCV_CCPPFLAGS += -DCACHE_LINE_WORDS=$(BSG_MACHINE_VCACHE_LINE_WORDS)
ifeq ($(warm-cache),yes)
RISCV_CCPPFLAGS += -DWARM_CACHE
endif
RISCV_LDFLAGS += -flto
RISCV_TARGET_OBJECTS = kernel.rvo
BSG_MANYCORE_KERNELS = main.riscv

include $(EXAMPLES_PATH)/cuda/riscv.mk
ifeq ($(HB_RISCV_TOOLCHAIN),llvm)
RISCV_CLANG_CCPPFLAGS := $(filter-out --target=% -mtune=% -mcpu=% -mabi=%,$(RISCV_CLANG_CCPPFLAGS)) $(RISCV_LLVM_CLANG_CCPPFLAGS)
ifeq ($(HB_RISCV_RUNTIME),compiler-rt)
RISCV_LDFLAGS := $(filter-out -lgcc,$(RISCV_LDFLAGS))
endif
RISCV_LLVM_LLC_FLAGS := $(RISCV_LLVM_LLC_FLAGS_OVERRIDE)
endif
###############################################################################
# Execution flow
#
# C_ARGS: Use this to pass arguments that you want to appear in argv
#         For SPMD tests C arguments are: <Path to RISC-V Binary> <Test Name>
#
# SIM_ARGS: Use this to pass arguments to the simulator
###############################################################################
C_ARGS ?= $(BSG_MANYCORE_KERNELS) vector_add

SIM_ARGS ?=

# Include platform-specific execution rules
include $(EXAMPLES_PATH)/execution.mk

###############################################################################
# Regression Flow
###############################################################################

regression: exec.log
	@grep "BSG REGRESSION TEST .*PASSED.*" $< > /dev/null

.DEFAULT_GOAL := help


wave:
	verdi -ssf debug.fsdb &
