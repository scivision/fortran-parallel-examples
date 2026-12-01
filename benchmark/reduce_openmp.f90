module romp

  use, intrinsic :: iso_fortran_env, only: real64
  use omp_lib, only: omp_get_wtime
  use rreport, only: report

  implicit none

contains

subroutine reduce_openmp(a, niter, checksum)
  integer, intent(in) :: niter
  real, volatile :: a(:)
  real(real64), intent(inout) :: checksum
  integer :: i, iter
  real :: s
  real(real64) :: t0, t1

  real(real64) :: timings(niter)

  do iter = 1, niter
    t0 = omp_get_wtime()
    s = 0.
    !$omp parallel do reduction(+:s)
    do i = 1, size(a)
      s = s + a(i)
    end do
    !$omp end parallel do
    t1 = omp_get_wtime()
    timings(iter) = t1 - t0
    checksum = checksum + real(s, real64)
  end do
  call report('OpenMP:       ', timings, 1, size(a))
end subroutine

end module
