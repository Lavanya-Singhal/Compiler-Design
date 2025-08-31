
CC = g++
CFLAGS = -std=c++11 -Wall
FLEX = flex
BISON = bison

# Source directories
SRC_DIR = src
TEST_DIR = test

# Object files
LEXICAL_OBJS = $(SRC_DIR)/main.o $(SRC_DIR)/lexer.o
SYNTAX_OBJS = $(SRC_DIR)/syntax_main.o $(SRC_DIR)/lexer.o $(SRC_DIR)/grammar.tab.o

# Executables
LEXICAL_EXEC = lexical_analyzer
SYNTAX_EXEC = syntax_analyzer

# Default target
.PHONY: all clean lexical syntax

all: $(LEXICAL_EXEC) $(SYNTAX_EXEC)

lexical: $(LEXICAL_EXEC)

syntax: $(SYNTAX_EXEC)

# Lexical analyzer
$(LEXICAL_EXEC): $(LEXICAL_OBJS)
	$(CC) $(CFLAGS) -o $@ $^

# Syntax analyzer  
$(SYNTAX_EXEC): $(SYNTAX_OBJS)
	$(CC) $(CFLAGS) -o $@ $^

# Compile main.cpp
$(SRC_DIR)/main.o: $(SRC_DIR)/main.cpp $(SRC_DIR)/tokens.h
	$(CC) $(CFLAGS) -c $< -o $@

# Compile syntax_main.cpp
$(SRC_DIR)/syntax_main.o: $(SRC_DIR)/syntax_main.cpp $(SRC_DIR)/tokens.h
	$(CC) $(CFLAGS) -c $< -o $@

# Generate lexer from flex file
$(SRC_DIR)/lexer.cpp: $(SRC_DIR)/lexer.l
	$(FLEX) -o $@ $<

# Compile lexer
$(SRC_DIR)/lexer.o: $(SRC_DIR)/lexer.cpp $(SRC_DIR)/tokens.h
	$(CC) $(CFLAGS) -c $< -o $@

# Generate parser from bison file
$(SRC_DIR)/grammar.tab.cpp $(SRC_DIR)/grammar.tab.h: $(SRC_DIR)/grammar.y
	$(BISON) -d -o $(SRC_DIR)/grammar.tab.cpp $<

# Compile parser
$(SRC_DIR)/grammar.tab.o: $(SRC_DIR)/grammar.tab.cpp $(SRC_DIR)/tokens.h
	$(CC) $(CFLAGS) -c $< -o $@

# Clean up generated files
clean:
	rm -f $(SRC_DIR)/*.o $(LEXICAL_EXEC) $(SYNTAX_EXEC)
	rm -f $(SRC_DIR)/lexer.cpp $(SRC_DIR)/grammar.tab.cpp $(SRC_DIR)/grammar.tab.h
	rm -f lexical_test_results.txt syntax_test_results.txt

# Test targets
test-lexical: $(LEXICAL_EXEC)
	./run.sh lexical

test-syntax: $(SYNTAX_EXEC)  
	./run.sh syntax

test-all: all
	./run.sh all
