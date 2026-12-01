module rreport

  use, intrinsic :: iso_fortran_env, only: int64, real64, error_unit
  use, intrinsic :: ieee_arithmetic, only: ieee_value, ieee_quiet_nan
  implicit none

contains

real(real64) function seconds(start, finish, clock_rate)
integer(int64), intent(in) :: start, finish, clock_rate

if (finish == start) then
  ! write(error_unit, '(a)') 'WARNING: system_clock did not advance'
  seconds = ieee_value(0.0_real64, ieee_quiet_nan)
else if (finish < start) then
  error stop 'system_clock wrapped'
else
  seconds = real(finish - start, real64) / real(clock_rate, real64)
end if

end function


subroutine report(label, samples, operations, n)
character(*), intent(in) :: label
real(real64), intent(in) :: samples(:)
integer, intent(in) :: operations, n
real(real64) :: sorted(size(samples)), value, median, rate
integer :: j, k, middle

sorted = samples
do j = 2, size(sorted)
  value = sorted(j)
  k = j - 1
  do while (k >= 1)
    if (sorted(k) <= value) exit
    sorted(k + 1) = sorted(k)
    k = k - 1
  end do
  sorted(k + 1) = value
end do
middle = size(sorted) / 2
if (mod(size(sorted), 2) == 0) then
  median = (sorted(middle) + sorted(middle + 1)) / 2
else
  median = sorted(middle + 1)
end if
rate = real(operations, real64) * real(n, real64) / median / 1e9_real64
print '(a,f12.6,a,f8.2,a)', label, median, ' median s/iter   ', rate, ' Gflops'
end subroutine

end module
