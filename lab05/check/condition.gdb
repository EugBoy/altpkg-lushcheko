set pagination off
set debuginfod enabled off
break generate if first == 2 && step == 3
commands
silent
printf "CHECK first=%ld last=%ld step=%ld\n", first, last, step
backtrace 2
continue
end
run 2 8 3 > /dev/null
