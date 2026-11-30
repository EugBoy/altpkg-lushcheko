set pagination off
set debuginfod enabled off
set $index = 0
break progression.c:17
commands
silent
set $index = $index + 1
if $index >= 2 && $index <= 3
printf "CHECK index=%d current=%ld\n", $index, current
end
continue
end
run 2 11 3 > /dev/null
