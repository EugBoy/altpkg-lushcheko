#include <stdio.h>

static int subtotal(int quantity, int price)
{
    int amount = quantity * price;
    int discount = amount / 10;
#ifdef INCORRECT
    return amount + discount;
#else
    return amount - discount;
#endif
}

static int invoice(int quantity, int price)
{
    return subtotal(quantity, price) + 2;
}

int main(void)
{
    printf("Total: %d\n", invoice(5, 20));
    return 0;
}
