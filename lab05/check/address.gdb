set pagination off
break sources/total.c:12
break sources/total.c:19
run
printf "PREPARE %p\n", &slot
continue
printf "APPLY %p\n", &slot
printf "POINTER %p\n", slot
backtrace
