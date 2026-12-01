program bench
  use, intrinsic :: iso_fortran_env, only: int64, real64, compiler_version, compiler_options

  use rreport, only: seconds, report
  use romp, only: reduce_openmp

  implicit none
  integer, parameter :: n = 10**7
  integer, parameter :: niter = 50
  real, allocatable, volatile :: a(:), b(:), c(:)
  real :: s
  real(real64) :: timings(niter), checksums(5)
  integer(int64) :: t0, t1, clock_rate
  integer :: i, iter

  allocate(a(n), b(n), c(n))
  call random_number(a)
  call random_number(b)
  c = 0.
  checksums = 0.
  call system_clock(count_rate=clock_rate)
  if (clock_rate <= 0) error stop 'system_clock is unavailable'

  print '(/,a)', '=== Mini Benchmark: ' // compiler_version() // ' ==='
  print '(a,i0,5x,a,i0)', 'N = ', n, 'iterations = ', niter

  print '(/,a,/)', 'Compiler options: '//compiler_options()

  ! 1. Reduction (sum)
  do iter = 1, niter
    call system_clock(count=t0)
    s = sum(a)
    call system_clock(count=t1)
    timings(iter) = seconds(t0, t1, clock_rate)
    checksums(1) = checksums(1) + real(s, real64)
  end do
  call report('sum:          ', timings, 1, n)

  ! 2. SAXPY
  do iter = 1, niter
    call system_clock(count=t0)
    c = 1.1 * a + b
    call system_clock(count=t1)
    timings(iter) = seconds(t0, t1, clock_rate)
    checksums(2) = checksums(2) + real(sum(c(1:10)), real64)
  end do
  call report('saxpy:        ', timings, 2, n)

  ! 3. DO CONCURRENT reduction
  do iter = 1, niter
    call system_clock(count=t0)
    s = 0.
    do concurrent (i = 1:n) reduce(+:s)
      s = s + a(i)
    end do
    call system_clock(count=t1)
    timings(iter) = seconds(t0, t1, clock_rate)
    checksums(3) = checksums(3) + real(s, real64)
  end do
  call report('concurrent:   ', timings, 1, n)

  ! 4. OpenMP reduction
  call reduce_openmp(a, niter, checksums(4), clock_rate)

  ! 5. Dot product
  do iter = 1, niter
    call system_clock(count=t0)
    s = dot_product(a, b)
    call system_clock(count=t1)
    timings(iter) = seconds(t0, t1, clock_rate)
    checksums(5) = checksums(5) + real(s, real64)
  end do
  call report('dot_product:  ', timings, 2, n)

  print *
  print '(a,5(1x,es16.8))', 'checksums:', checksums

end program
