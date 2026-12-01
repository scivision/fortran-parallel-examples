module romp

  use, intrinsic :: iso_fortran_env, only: int64, real64
  use rreport, only: seconds, report

  implicit none

contains

subroutine reduce_openmp(a, niter, checksum, clock_rate)
  integer, intent(in) :: niter
  integer(int64), intent(in) :: clock_rate
  real, volatile :: a(:)
  real(real64), intent(inout) :: checksum
  integer :: i, iter
  real :: s
  integer(int64) :: t0, t1

  real(real64) :: timings(niter)

  do iter = 1, niter
    call system_clock(count=t0)
    s = 0.
    !$omp parallel do reduction(+:s)
    do i = 1, size(a)
      s = s + a(i)
    end do
    !$omp end parallel do
    call system_clock(count=t1)
    timings(iter) = seconds(t0, t1, clock_rate)
    checksum = checksum + real(s, real64)
  end do
  call report('OpenMP:       ', timings, 1, size(a))
end subroutine

end module
