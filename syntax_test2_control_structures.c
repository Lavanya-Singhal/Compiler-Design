
#include <stdio.h>

int main() {
    int i, sum = 0;
    int arr[10];
    
    // For loop
    for (i = 0; i < 10; i++) {
        arr[i] = i * 2;
        sum += arr[i];
    }
    
    // While loop
    i = 0;
    while (i < 5) {
        printf("Value: %d\n", arr[i]);
        i++;
    }
    
    // Do-while loop
    do {
        sum--;
    } while (sum > 50);
    
    // Switch statement
    switch (i) {
        case 1:
            printf("One\n");
            break;
        case 2:
            printf("Two\n");
            break;
        default:
            printf("Other\n");
            break;
    }
    
    return 0;
}
