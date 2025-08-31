
#include <stdio.h>

struct Point {
    int x;
    int y;
};

struct Student {
    char name[50];
    int age;
    float gpa;
};

int main() {
    struct Point p1 = {10, 20};
    struct Point *ptr;
    
    ptr = &p1;
    
    printf("Point: (%d, %d)\n", p1.x, p1.y);
    printf("Via pointer: (%d, %d)\n", ptr->x, ptr->y);
    
    // Pointer arithmetic
    int arr[] = {1, 2, 3, 4, 5};
    int *p = arr;
    
    for (int i = 0; i < 5; i++) {
        printf("%d ", *(p + i));
    }
    printf("\n");
    
    return 0;
}
