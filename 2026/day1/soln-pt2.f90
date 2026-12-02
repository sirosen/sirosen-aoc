program soln
    implicit none

    character (len=*), parameter :: filename = "input.txt"

    ! lines are short in the input, thank goodness... otherwise this would need to
    ! be dynamic too! :D
    character(len=10) :: line

    integer, allocatable :: input_values(:), tmp_array(:)
    integer :: num_records, arrsize, io, istat, lineval, i

    integer :: counters(1000) = 0

    integer :: least_common(3)

    num_records = 0; allocate(input_values(1))

    open(newunit=io, file=filename, status="old", action="read")
    do
        read (io, '(a)', iostat=istat) line
        if (istat /= 0) exit
        read (line, *) lineval
        ! print *, 'read value: ', lineval
        num_records = num_records + 1
        if (num_records > size(input_values)) then
            allocate(tmp_array(size(input_values) * 2))
            tmp_array(:size(input_values)) = input_values
            call move_alloc(tmp_array, input_values)
        endif
        input_values(num_records) = lineval
    enddo
    close(io)

    do i=1, num_records
        lineval = input_values(i)
        counters(lineval) = counters(lineval) + 1
    enddo

    least_common = three_least_common(1000, counters)
    do i=1, 3
        print '("val[",I0,"]=",I0)', i, least_common(i)
    enddo

    print '("solution: ", I0)', least_common(1) * least_common(2) * least_common(3)

    contains

    function three_least_common(n, counters) result(r)
        implicit none
        integer, intent(in) :: n
        integer, intent(in) :: counters(n)
        integer :: r(3)
        integer :: i, j, min_count = 0

        do j=1, n
            if (counters(j) == 0) cycle
            if (min_count /= 0 .and. counters(j) >= min_count) cycle
            min_count = counters(j)
        enddo
        print '(I0)', min_count

        do i = 1, 3
            do while (r(i) == 0)
                do j=1, n
                    if (counters(j) /= min_count) cycle
                    if (ANY(r == j)) cycle
                    r(i) = j
                    exit
                end do
                if (r(i) == 0) then
                  min_count = min_count + 1
                end if
            end do
        end do
    end function three_least_common
end program soln
