FOPTIM ?= -O3

ifeq ($(OS),Windows_NT)
  SHELL := pwsh.exe
  .SHELLFLAGS := -NoLogo -NoProfile -NonInteractive -Command
  NCPU ?= $(NUMBER_OF_PROCESSORS)
  EXEEXT := .exe
  MKDIR = New-Item -ItemType Directory -Force -Path "$(subst /,\,$(1))" -ErrorAction Stop | Out-Null
  FIND_COMPILER = $(shell if (Get-Command -Name '$(_bin)' -CommandType Application -ErrorAction SilentlyContinue) { 'yes' })
  COMPILE = $$ErrorActionPreference = 'Stop'; Set-Location "$(subst /,\,$(_bdir))"; & $(_bin) $(FOPTIM) $(_flags) $(addprefix ../../,$(SRC)) -o ../../$@; exit $$LASTEXITCODE
else
  NCPU ?= $(shell nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 1)
  EXEEXT :=
  MKDIR = mkdir -p "$(1)"
  FIND_COMPILER = $(shell command -v '$(_bin)' >/dev/null 2>&1 && echo yes)
  COMPILE = cd "$(_bdir)" && $(_bin) $(FOPTIM) $(_flags) $(addprefix ../../,$(SRC)) -o ../../$@
endif

# Compiler definitions: name | binary | extra flags | build subdir
# Separate multiple flags with ~ so each definition remains one make word.
# Order here controls the default BENCHMARKS list
COMPILERS := \
  flang|$(or $(FLANG),flang)|-fdo-concurrent-to-openmp=host~-fopenmp|flang \
  gnu|$(or $(GFORTRAN),gfortran)|-ftree-parallelize-loops=$(NCPU)~-fopenmp|gnu \
  ifx|$(or $(IFX),ifx)|$(if $(filter Windows_NT,$(OS)),-Qopenmp~-Qparallel,-qopenmp~-parallel)|ifx \
  px|$(or $(NVFORTRAN),nvfortran)|-stdpar=multicore~-tp=px|nvhpc_px \
  n1|$(or $(NVFORTRAN),nvfortran)|-stdpar=multicore~-mcpu=neoverse-n1|nvhpc_n1

empty :=
space := $(empty) $(empty)

# Auto-detect which compilers exist (unless BENCHMARKS is set)
ifeq ($(origin BENCHMARKS),undefined)
  BENCHMARKS :=
  $(foreach c,$(COMPILERS), \
    $(eval _bin := $(word 2,$(subst |, ,$(c)))) \
    $(eval _name := bench_$(word 1,$(subst |, ,$(c)))) \
    $(if $(FIND_COMPILER), \
      $(eval BENCHMARKS += $(_name))))
endif

SRC := report.f90 reduce_openmp.f90 bench.f90

.PHONY: all test clean
all: $(addprefix build/,$(addsuffix $(EXEEXT),$(BENCHMARKS)))
	$(if $(strip $(BENCHMARKS)),,$(error No benchmark compilers found on PATH))

test: all
ifeq ($(OS),Windows_NT)
	@$$ErrorActionPreference = 'Stop'; foreach ($$b in "$(BENCHMARKS)".Split(' ', [System.StringSplitOptions]::RemoveEmptyEntries)) { & ".\build\$$b$(EXEEXT)"; if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE } }
else
	@set -e; for b in $(BENCHMARKS); do ./build/$$b$(EXEEXT); done
endif

build/.gitignore:
	$(call MKDIR,build)
ifeq ($(OS),Windows_NT)
	@Set-Content -LiteralPath "$@" -Value '*' -Encoding ascii -ErrorAction Stop
else
	@printf '*\n' > $@
endif

# Generic rule
build/bench_%$(EXEEXT): $(SRC) Makefile | build/.gitignore
	$(eval _entry := $(filter $*|%,$(COMPILERS)))
	$(eval _bin   := $(word 2,$(subst |, ,$(_entry))))
	$(eval _flags := $(subst ~,$(space),$(word 3,$(subst |, ,$(_entry)))))
	$(eval _bdir  := build/$(word 4,$(subst |, ,$(_entry))))
	$(call MKDIR,$(_bdir))
	$(COMPILE)

clean:
ifeq ($(OS),Windows_NT)
	@if (Test-Path -LiteralPath 'build') { Remove-Item -LiteralPath 'build' -Recurse -Force -ErrorAction Stop }
else
	rm -r build
endif
