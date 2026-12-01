FOPTIM ?= -O3

ifeq ($(OS),Windows_NT)
SHELL := pwsh.exe
.SHELLFLAGS := -NoLogo -NoProfile -NonInteractive -Command
NCPU ?= $(NUMBER_OF_PROCESSORS)
EXEEXT = .exe
make-directory = New-Item -ItemType Directory -Force -Path "$(subst /,\,$(1))" -ErrorAction Stop | Out-Null
run-compiler = $$ErrorActionPreference = 'Stop'; Set-Location "$(subst /,\,$(1))"; $(2); exit $$LASTEXITCODE
else ifeq ($(shell uname -s), Linux)
NCPU ?= $(shell nproc)
else ifeq ($(shell uname -s), Darwin)
NCPU ?= $(shell sysctl -n hw.ncpu)
else
NCPU ?= 1
endif

ifneq ($(OS),Windows_NT)
make-directory = mkdir -p "$(1)"
run-compiler = cd "$(1)" && $(2)
endif

FLANG ?= flang
GFORTRAN ?= gfortran
NVFORTRAN ?= nvfortran
IFX ?= ifx

ifeq ($(origin BENCHMARKS),undefined)
ifeq ($(OS),Windows_NT)
find-compiler = $(shell if (Get-Command -Name '$(1)' -CommandType Application -ErrorAction SilentlyContinue) { '$(2)' })
else
find-compiler = $(shell command -v '$(1)' >/dev/null 2>&1 && printf '%s' '$(2)')
endif
BENCHMARKS := $(call find-compiler,$(FLANG),bench_flang) \
              $(call find-compiler,$(GFORTRAN),bench_gnu) \
              $(call find-compiler,$(IFX),bench_ifx) \
			  $(call find-compiler,$(NVFORTRAN),bench_px) \
              $(call find-compiler,$(NVFORTRAN),bench_n1)
endif

DOCUR_FLANG ?= -fdo-concurrent-to-openmp=host -fopenmp
DOCUR_GNU ?= -ftree-parallelize-loops=$(NCPU) -fopenmp
DOCUR_NVHPC ?= -stdpar=multicore
ifeq ($(OS),Windows_NT)
DOCUR_IFX ?= -Qopenmp -Qparallel
else
DOCUR_IFX ?= -qopenmp -parallel
endif

SRC = report.f90 reduce_openmp.f90 bench.f90

nvhpc_px_bdir = build/nvhpc_px
nvhpc_n1_bdir = build/nvhpc_n1
nvhpc_bdir = build/nvhpc
gnu_bdir = build/gnu
flang_bdir = build/flang
ifx_bdir = build/ifx

.PHONY: all test
all: $(addprefix build/,$(addsuffix $(EXEEXT),$(BENCHMARKS)))
ifeq ($(strip $(BENCHMARKS)),)
	$(error No benchmark compilers selected or found on PATH)
endif

test: all
ifeq ($(OS),Windows_NT)
	@$$ErrorActionPreference = 'Stop'; foreach ($$bench in "$(BENCHMARKS)".Split(' ', [System.StringSplitOptions]::RemoveEmptyEntries)) { & ".\build\$$bench$(EXEEXT)"; if ($$LASTEXITCODE -ne 0) { exit $$LASTEXITCODE } }
else
	@set -e; for bench in $(BENCHMARKS); do ./build/$$bench; done
endif

build/.gitignore:
	$(call make-directory,build)
ifeq ($(OS),Windows_NT)
	Set-Content -LiteralPath "$@" -Value '*' -Encoding ascii -ErrorAction Stop
else
	printf '*\n' > "$@"
endif

build/bench_flang$(EXEEXT) build/bench_gnu$(EXEEXT) build/bench_px$(EXEEXT) build/bench_n1$(EXEEXT) build/bench_ifx$(EXEEXT): | build/.gitignore

build/bench_flang$(EXEEXT): $(SRC) Makefile
	$(call make-directory,$(flang_bdir))
	$(call run-compiler,$(flang_bdir),$(FLANG) $(FOPTIM) $(DOCUR_FLANG) $(addprefix ../../,$(SRC)) -o ../../$@)

build/bench_gnu$(EXEEXT): $(SRC) Makefile
	$(call make-directory,$(gnu_bdir))
	$(call run-compiler,$(gnu_bdir),$(GFORTRAN) $(FOPTIM) $(DOCUR_GNU) $(addprefix ../../,$(SRC)) -o ../../$@)

build/bench_px$(EXEEXT): $(SRC) Makefile
	$(call make-directory,$(nvhpc_px_bdir))
	$(call run-compiler,$(nvhpc_px_bdir),$(NVFORTRAN) $(FOPTIM) $(DOCUR_NVHPC) -tp=px $(addprefix ../../,$(SRC)) -o ../../$@)

build/bench_n1$(EXEEXT): $(SRC) Makefile
	$(call make-directory,$(nvhpc_n1_bdir))
	$(call run-compiler,$(nvhpc_n1_bdir),$(NVFORTRAN) $(FOPTIM) $(DOCUR_NVHPC) -mcpu=neoverse-n1 $(addprefix ../../,$(SRC)) -o ../../$@)

build/bench_ifx$(EXEEXT): $(SRC) Makefile
	$(call make-directory,$(ifx_bdir))
	$(call run-compiler,$(ifx_bdir),$(IFX) $(FOPTIM) $(DOCUR_IFX) $(addprefix ../../,$(SRC)) -o ../../$@)

clean:
	rm -r build
