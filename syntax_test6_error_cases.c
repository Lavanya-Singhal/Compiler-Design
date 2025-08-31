
// This file contains syntax errors for testing error detection

#include <stdio.h>

int main() {
    int x = 10
    // Missing semicolon above
    
    if (x > 5 {
        // Missing closing parenthesis
        printf("x is greater than 5\n");
    }
    
    for (int i = 0; i < 10; i++ {
        // Missing closing parenthesis
        printf("%d\n", i);
    
    // Missing closing brace for for loop
    
    int arr[5] = {1, 2, 3, 4, 5;
    // Missing closing brace for array initialization
    
    return 0;
// Missing closing brace for main function
