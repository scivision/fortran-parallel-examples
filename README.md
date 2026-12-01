# Fortran Parallel Examples

[![cmake](https://github.com/scivision/fortran-parallel-examples/actions/workflows/cmake.yml/badge.svg)](https://github.com/scivision/fortran-parallel-examples/actions/workflows/cmake.yml)
[![oneapi-linux](https://github.com/scivision/fortran-parallel-examples/actions/workflows/oneapi-linux.yml/badge.svg)](https://github.com/scivision/fortran-parallel-examples/actions/workflows/oneapi-linux.yml)

Examples of parallel runtimes from native Fortran syntax.
[direct MPI operations](https://github.com/scivision/fortran-mpi-examples)
or
[Fortran Coarrays](https://github.com/scivision/fortran-coarray-examples)
are in separate repos.

Examples include:

* do concurrent: including Fortran 202x "reduce" syntax
* OpenACC: directive for Fortran
* openmp: OpenMP threading examples

## do concurrent

`do concurrent` was enhanced in Fortran 202x including "reduce" syntax.
Intel oneAPI
[requires OpenMP](https://www.intel.com/content/www/us/en/docs/fortran-compiler/developer-guide-reference/2026-0/do-concurrent.html)
to parallelize `do concurrent`.
The LLVM Flang compiler team has written a thoughtful
[article](https://flang.llvm.org/docs/DoConcurrent.html)
on the characteristics and limitations of `do concurrent` parallelization.

## OpenMP

macOS users may need to
[install OpenMP library](https://gist.github.com/scivision/16c2ca1dc250f54d34f1a1a35596f4a0).

## OpenACC

Not every compiler supports OpenACC.
For example, Intel oneAPI does not support OpenACC, but provides a
[migration tool](https://www.intel.com/content/www/us/en/developer/articles/technical/migration-of-openacc-api-to-openmp-api.html)
from OpenACC to OpenMP.

NVIDIA HPC SDK generally shows 10s of percent runtime improvement with OpenACC on this example.
Other compilers like GCC might show little advantage.

## Mini benchmark

Build and run mini reduction benchmarks from "benchmark/" directory with:

```sh
make test
```

On Windows, use `mingw32-make test` and the compilers available on `PATH`.

Compilers must support the Fortran `do concurrent` reduction syntax.
GNU uses automatic loop parallelization; it may leave floating-point reductions serial.
Compiler module files are kept in separate directories under `benchmark/build`.
Executables are also placed under `benchmark/build`, which is ignored by Git.
Timings use the OpenMP wall-clock timer `omp_get_wtime`.

With NVHPC available in your environment, compare the two CPU targets with:

```sh
make test BENCHMARKS="bench_px bench_n1"
```

Use `make` to build without running. Compiler commands, `FOPTIM`, `NCPU`, and
the `DOCUR_*` flags can be overridden on the make command line.
Use `make -B` to rebuild after changing compiler flags.
