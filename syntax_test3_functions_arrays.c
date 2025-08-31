
#include <stdio.h>

int add(int a, int b);
void printArray(int arr[], int size);

int add(int a, int b) {
    return a + b;
}

void printArray(int arr[], int size) {
    int i;
    for (i = 0; i < size; i++) {
        printf("%d ", arr[i]);
    }
    printf("\n");
}

int main() {
    int numbers[5] = {1, 2, 3, 4, 5};
    int result;
    
    result = add(10, 20);
    printf("Result: %d\n", result);
    
    printArray(numbers, 5);
    
    // Multi-dimensional array
    int matrix[2][3] = {{1, 2, 3}, {4, 5, 6}};
    
    return 0;
}
