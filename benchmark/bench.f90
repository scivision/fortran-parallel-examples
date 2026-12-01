program bench
  use, intrinsic :: iso_fortran_env, only: real64, compiler_version, compiler_options
  use omp_lib, only: omp_get_wtime

  use rreport, only: report
  use romp, only: reduce_openmp

  implicit none
  integer, parameter :: n = 10**7
  integer, parameter :: niter = 50
  real, allocatable, volatile :: a(:), b(:), c(:)
  real :: s
  real(real64) :: timings(niter), checksums(5), t0, t1
  integer :: i, iter

  call random_init(.false., .false.)

  allocate(a(n), b(n), c(n))
  call random_number(a)
  call random_number(b)
  c = 0.
  checksums = 0.

  print '(/,a)', '=== Mini Benchmark: ' // compiler_version() // ' ==='
  print '(a,i0,5x,a,i0)', 'N = ', n, 'iterations = ', niter

  print '(/,a,/)', 'Compiler options: '//compiler_options()

  ! 1. Reduction (sum)
  do iter = 1, niter
    t0 = omp_get_wtime()
    s = sum(a)
    t1 = omp_get_wtime()
    timings(iter) = t1 - t0
    checksums(1) = checksums(1) + real(s, real64)
  end do
  call report('sum:          ', timings, 1, n)

  ! 2. SAXPY
  do iter = 1, niter
    t0 = omp_get_wtime()
    c = 1.1 * a + b
    t1 = omp_get_wtime()
    timings(iter) = t1 - t0
    checksums(2) = checksums(2) + real(sum(c(1:10)), real64)
  end do
  call report('saxpy:        ', timings, 2, n)

  ! 3. DO CONCURRENT reduction
  do iter = 1, niter
    t0 = omp_get_wtime()
    s = 0.
    do concurrent (i = 1:n) reduce(+:s)
      s = s + a(i)
    end do
    t1 = omp_get_wtime()
    timings(iter) = t1 - t0
    checksums(3) = checksums(3) + real(s, real64)
  end do
  call report('concurrent:   ', timings, 1, n)

  ! 4. OpenMP reduction
  call reduce_openmp(a, niter, checksums(4))

  ! 5. Dot product
  do iter = 1, niter
    t0 = omp_get_wtime()
    s = dot_product(a, b)
    t1 = omp_get_wtime()
    timings(iter) = t1 - t0
    checksums(5) = checksums(5) + real(s, real64)
  end do
  call report('dot_product:  ', timings, 2, n)

  print *
  print '(a,5(1x,es16.8))', 'checksums:', checksums

end program
