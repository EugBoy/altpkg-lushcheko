set pagination off
set debuginfod enabled off
break progression.c:17
commands
silent
if current >= 5 && current <= 8
printf "CHECK current=%ld\n", current
end
continue
end
run 2 8 3 > /dev/null
