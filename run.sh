
#!/bin/bash

# Script to run both lexical and syntax analyzers on test cases

LEXICAL_EXECUTABLE="./lexical_analyzer"
SYNTAX_EXECUTABLE="./syntax_analyzer"
TEST_DIR="test"
LEXICAL_OUTPUT="lexical_test_results.txt"
SYNTAX_OUTPUT="syntax_test_results.txt"

# Function to check if executable exists
check_executable() {
    if [ ! -f "$1" ]; then
        echo "Error: Executable '$1' not found. Please run 'make' first."
        exit 1
    fi
}

# Check if test directory exists
if [ ! -d "$TEST_DIR" ]; then
    echo "Error: Test directory '$TEST_DIR' not found."
    exit 1
fi

# Parse command line arguments
ANALYZER_TYPE="all"
if [ $# -gt 0 ]; then
    ANALYZER_TYPE="$1"
fi

case "$ANALYZER_TYPE" in
    "lexical")
        echo "Running Lexical Analyzer only..."
        check_executable "$LEXICAL_EXECUTABLE"
        
        # Clear previous output file
        > "$LEXICAL_OUTPUT"
        
        {
            echo "Running Lexical Analyzer on all test cases..."
            echo "=================================================="

            # Run tests on all .c files in test directory (excluding syntax test files)
            for test_file in "$TEST_DIR"/*.c; do
                if [ -f "$test_file" ] && [[ ! "$(basename "$test_file")" =~ ^syntax_ ]]; then
                    echo
                    echo "Testing: $(basename "$test_file")"
                    echo "----------------------------------------"
                    "$LEXICAL_EXECUTABLE" "$test_file"
                    echo
                fi
            done

            echo "=================================================="
            echo "Lexical analysis completed."
        } | tee "$LEXICAL_OUTPUT"
        ;;
        
    "syntax")
        echo "Running Syntax Analyzer only..."
        check_executable "$SYNTAX_EXECUTABLE"
        
        # Clear previous output file
        > "$SYNTAX_OUTPUT"
        
        {
            echo "Running Syntax Analyzer on syntax test cases..."
            echo "=================================================="

            # Run tests on syntax test files and basic test files
            for test_file in "$TEST_DIR"/syntax_*.c "$TEST_DIR"/test1_basic.c "$TEST_DIR"/test2_operators.c "$TEST_DIR"/test3_control_flow.c; do
                if [ -f "$test_file" ]; then
                    echo
                    echo "Testing: $(basename "$test_file")"
                    echo "----------------------------------------"
                    "$SYNTAX_EXECUTABLE" "$test_file"
                    echo
                fi
            done

            echo "=================================================="
            echo "Syntax analysis completed."
        } | tee "$SYNTAX_OUTPUT"
        ;;
        
    "all"|*)
        echo "Running both Lexical and Syntax Analyzers..."
        check_executable "$LEXICAL_EXECUTABLE"
        check_executable "$SYNTAX_EXECUTABLE"
        
        # Clear previous output files
        > "$LEXICAL_OUTPUT"
        > "$SYNTAX_OUTPUT"
        
        echo "=== LEXICAL ANALYSIS ==="
        {
            echo "Running Lexical Analyzer on all test cases..."
            echo "=================================================="

            # Run lexical tests on all .c files in test directory (excluding syntax test files)
            for test_file in "$TEST_DIR"/*.c; do
                if [ -f "$test_file" ] && [[ ! "$(basename "$test_file")" =~ ^syntax_ ]]; then
                    echo
                    echo "Testing: $(basename "$test_file")"
                    echo "----------------------------------------"
                    "$LEXICAL_EXECUTABLE" "$test_file"
                    echo
                fi
            done

            echo "=================================================="
            echo "Lexical analysis completed."
        } | tee "$LEXICAL_OUTPUT"
        
        echo
        echo "=== SYNTAX ANALYSIS ==="
        {
            echo "Running Syntax Analyzer on syntax test cases..."
            echo "=================================================="

            # Run syntax tests on syntax test files and basic test files
            for test_file in "$TEST_DIR"/syntax_*.c "$TEST_DIR"/test1_basic.c "$TEST_DIR"/test2_operators.c "$TEST_DIR"/test3_control_flow.c; do
                if [ -f "$test_file" ]; then
                    echo
                    echo "Testing: $(basename "$test_file")"
                    echo "----------------------------------------"
                    "$SYNTAX_EXECUTABLE" "$test_file"
                    echo
                fi
            done

            echo "=================================================="
            echo "Syntax analysis completed."
        } | tee "$SYNTAX_OUTPUT"
        ;;
esac

echo
echo "Test results saved to:"
if [[ "$ANALYZER_TYPE" == "lexical" || "$ANALYZER_TYPE" == "all" ]]; then
    echo "  Lexical: $LEXICAL_OUTPUT"
fi
if [[ "$ANALYZER_TYPE" == "syntax" || "$ANALYZER_TYPE" == "all" ]]; then
    echo "  Syntax: $SYNTAX_OUTPUT"
fi

echo
echo "Usage: $0 [lexical|syntax|all]"
echo "  lexical - Run only lexical analyzer"
echo "  syntax  - Run only syntax analyzer" 
echo "  all     - Run both analyzers (default)"
