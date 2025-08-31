
#include <stdio.h>

typedef int Integer;
typedef struct {
    int data;
    char name[20];
} DataRecord;

enum Status {
    ACTIVE = 1,
    INACTIVE = 0,
    PENDING = 2
};

class Calculator {
public:
    int add(int a, int b);
    int subtract(int a, int b);
private:
    int result;
protected:
    bool isValid;
};

static int globalCounter = 0;
const double PI = 3.14159;

int main() {
    Integer num = 100;
    DataRecord record;
    enum Status currentStatus = ACTIVE;
    
    // Goto statement
    goto skip_section;
    
    printf("This will be skipped\n");
    
skip_section:
    printf("Jumped to this section\n");
    
    // Complex expressions
    int complex = (num + 5) * 2 - (10 / 2) % 3;
    bool condition = (num >= 50) && (currentStatus == ACTIVE);
    
    // Bitwise operations
    int bitwiseResult = num << 2;
    bitwiseResult |= 0xFF;
    bitwiseResult &= ~0x0F;
    
    return 0;
}

int Calculator::add(int a, int b) {
    result = a + b;
    return result;
}

int Calculator::subtract(int a, int b) {
    result = a - b;
    return result;
}
