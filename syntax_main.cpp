
#include <iostream>
#include <cstdio>
#include "tokens.h"

extern int yyparse();
extern FILE* yyin;
extern int yylineno;
extern int syntax_errors;
extern int token_count;
extern int num_errors;

// External token storage from grammar.y
typedef struct {
    char* lexeme;
    char* token_type;
} TokenPair;

extern TokenPair tokens[];

int main(int argc, char* argv[]) {
    if (argc < 2) {
        std::cerr << "Usage: " << argv[0] << " <input_file>" << std::endl;
        return 1;
    }

    FILE* file = fopen(argv[1], "r");
    if (!file) {
        std::cerr << "Error: Could not open file " << argv[1] << std::endl;
        return 1;
    }

    yyin = file;
    
    // Parse the input
    int result = yyparse();
    
    fclose(file);

    // Check for errors
    if (num_errors > 0) {
        std::cerr << "\nLexical analysis failed with " << num_errors << " errors." << std::endl;
        return 1;
    } else if (syntax_errors > 0) {
        std::cerr << "\nSyntax analysis failed with " << syntax_errors << " errors." << std::endl;
        return 1;
    } else if (result == 0) {
        // Print the token table
        printf("%-25s %s\n", "Token", "Token_Type");
        printf("----------------------------------------\n");
        
        for (int i = 0; i < token_count; i++) {
            printf("%-25s %s\n", tokens[i].lexeme, tokens[i].token_type);
        }
        
        std::cout << "\nSyntax analysis completed successfully." << std::endl;
        return 0;
    } else {
        std::cerr << "\nSyntax analysis failed." << std::endl;
        return 1;
    }
}
