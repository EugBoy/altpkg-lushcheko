#include <stdio.h>
#include <stdlib.h>

static int total;

static int *prepare(int quantity, int price)
{
    int *slot;

    total = quantity * price + 12;
    slot = &total;
    return slot;
}

static int apply(int discount)
{
    int *slot;

    slot = &total;
    *slot -= discount;
    return total;
}

static int invoice(int quantity, int price, int discount)
{
    prepare(quantity, price);
    return apply(discount);
}

int main(int argc, char **argv)
{
    int discount = (argc > 1) ? atoi(argv[1]) : 92;

    printf("Total: %d\n", invoice(5, 20, discount));
    return 0;
}
