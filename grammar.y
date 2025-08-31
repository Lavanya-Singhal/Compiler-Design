
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tokens.h"

extern int yylex();
extern int yylineno;
extern char* yytext;
extern FILE* yyin;
extern int num_errors;

void yyerror(const char* s);
int syntax_errors = 0;
int token_count = 0;

// Structure to store tokens for printing
typedef struct {
    char* lexeme;
    char* token_type;
} TokenPair;

TokenPair tokens[10000];  // Large enough buffer for tokens

// Function to save token for later printing
void save_token(const char* lexeme, const char* token_type) {
    tokens[token_count].lexeme = strdup(lexeme);
    tokens[token_count].token_type = strdup(token_type);
    token_count++;
}

// Override yylex to save tokens
int saved_yylex() {
    int token = yylex();
    if (token != 0) {
        save_token(yytext, token_to_string((TokenType)token));
    }
    return token;
}

#define yylex saved_yylex
%}

%union {
    char* string;
    int number;
    float floatval;
    char character;
}

%token <string> IDENTIFIER
%token <number> INTEGER_LITERAL
%token <floatval> FLOAT_LITERAL
%token <character> CHAR_LITERAL
%token <string> STRING_LITERAL

%token KEYWORD_INT KEYWORD_CHAR KEYWORD_FLOAT KEYWORD_DOUBLE KEYWORD_VOID
%token KEYWORD_IF KEYWORD_ELSE KEYWORD_FOR KEYWORD_WHILE KEYWORD_RETURN
%token KEYWORD_BREAK KEYWORD_CONTINUE KEYWORD_DO KEYWORD_SWITCH KEYWORD_CASE
%token KEYWORD_DEFAULT KEYWORD_GOTO KEYWORD_ENUM KEYWORD_STRUCT KEYWORD_UNION
%token KEYWORD_TYPEDEF KEYWORD_STATIC KEYWORD_AUTO KEYWORD_CONST KEYWORD_SIZEOF
%token KEYWORD_CLASS KEYWORD_PUBLIC KEYWORD_PRIVATE KEYWORD_PROTECTED
%token KEYWORD_NEW KEYWORD_DELETE KEYWORD_USING KEYWORD_NAMESPACE
%token KEYWORD_BOOL KEYWORD_LONG KEYWORD_TRUE KEYWORD_FALSE

%token OP_PLUS OP_MINUS OP_MULTIPLY OP_DIVIDE OP_MODULO
%token OP_INCREMENT OP_DECREMENT OP_ASSIGN
%token OP_ADD_ASSIGN OP_SUB_ASSIGN OP_MUL_ASSIGN OP_DIV_ASSIGN OP_MOD_ASSIGN
%token OP_EQUAL OP_NOT_EQUAL OP_LESS_THAN OP_GREATER_THAN
%token OP_LESS_THAN_EQUAL OP_GREATER_THAN_EQUAL
%token OP_LOGICAL_AND OP_LOGICAL_OR OP_LOGICAL_NOT
%token OP_BITWISE_AND OP_BITWISE_OR OP_BITWISE_XOR OP_BITWISE_NOT
%token OP_LSHIFT OP_RSHIFT

%token SEMICOLON COMMA OPEN_PARENTHESIS CLOSE_PARENTHESIS
%token OPEN_BRACKET CLOSE_BRACKET OPEN_CURLY_BRACKET CLOSE_CURLY_BRACKET
%token COLON DOT POINTER_ARROW

%token PREPROCESSOR_DIRECTIVE ERROR_TOKEN

%right OP_ASSIGN OP_ADD_ASSIGN OP_SUB_ASSIGN OP_MUL_ASSIGN OP_DIV_ASSIGN OP_MOD_ASSIGN
%left OP_LOGICAL_OR
%left OP_LOGICAL_AND
%left OP_BITWISE_OR
%left OP_BITWISE_XOR
%left OP_BITWISE_AND
%left OP_EQUAL OP_NOT_EQUAL
%left OP_LESS_THAN OP_GREATER_THAN OP_LESS_THAN_EQUAL OP_GREATER_THAN_EQUAL
%left OP_LSHIFT OP_RSHIFT
%left OP_PLUS OP_MINUS
%left OP_MULTIPLY OP_DIVIDE OP_MODULO
%right OP_LOGICAL_NOT OP_BITWISE_NOT OP_INCREMENT OP_DECREMENT UNARY_MINUS
%left OPEN_BRACKET DOT POINTER_ARROW
%left OPEN_PARENTHESIS

%start program

%%

program: 
    translation_unit
    ;

translation_unit:
    external_declaration
    | translation_unit external_declaration
    ;

external_declaration:
    function_definition
    | declaration
    | class_declaration
    | preprocessor_directive
    ;

preprocessor_directive:
    PREPROCESSOR_DIRECTIVE
    ;

declaration:
    declaration_specifiers SEMICOLON
    | declaration_specifiers init_declarator_list SEMICOLON
    | struct_declaration_standalone
    | enum_declaration
    | typedef_declaration
    ;

declaration_specifiers:
    storage_class_specifier
    | storage_class_specifier declaration_specifiers
    | type_specifier
    | type_specifier declaration_specifiers
    | type_qualifier
    | type_qualifier declaration_specifiers
    ;

storage_class_specifier:
    KEYWORD_STATIC
    | KEYWORD_AUTO
    ;

type_specifier:
    KEYWORD_VOID
    | KEYWORD_CHAR
    | KEYWORD_INT
    | KEYWORD_FLOAT
    | KEYWORD_DOUBLE
    | KEYWORD_BOOL
    | KEYWORD_LONG
    | struct_or_union_specifier
    | enum_specifier
    | IDENTIFIER
    ;

type_qualifier:
    KEYWORD_CONST
    ;

struct_or_union_specifier:
    struct_or_union IDENTIFIER OPEN_CURLY_BRACKET struct_declaration_list CLOSE_CURLY_BRACKET
    | struct_or_union OPEN_CURLY_BRACKET struct_declaration_list CLOSE_CURLY_BRACKET
    | struct_or_union IDENTIFIER
    ;

struct_or_union:
    KEYWORD_STRUCT
    | KEYWORD_UNION
    ;

struct_declaration_list:
    struct_declaration
    | struct_declaration_list struct_declaration
    ;

struct_declaration:
    specifier_qualifier_list struct_declarator_list SEMICOLON
    ;

struct_declaration_standalone:
    struct_or_union_specifier SEMICOLON
    ;

specifier_qualifier_list:
    type_specifier specifier_qualifier_list
    | type_specifier
    | type_qualifier specifier_qualifier_list
    | type_qualifier
    ;

struct_declarator_list:
    struct_declarator
    | struct_declarator_list COMMA struct_declarator
    ;

struct_declarator:
    declarator
    ;

enum_specifier:
    KEYWORD_ENUM IDENTIFIER OPEN_CURLY_BRACKET enumerator_list CLOSE_CURLY_BRACKET
    | KEYWORD_ENUM OPEN_CURLY_BRACKET enumerator_list CLOSE_CURLY_BRACKET
    | KEYWORD_ENUM IDENTIFIER
    ;

enumerator_list:
    enumerator
    | enumerator_list COMMA enumerator
    ;

enumerator:
    IDENTIFIER
    | IDENTIFIER OP_ASSIGN constant_expression
    ;

init_declarator_list:
    init_declarator
    | init_declarator_list COMMA init_declarator
    ;

init_declarator:
    declarator
    | declarator OP_ASSIGN initializer
    ;

declarator:
    pointer direct_declarator
    | direct_declarator
    ;

direct_declarator:
    IDENTIFIER
    | OPEN_PARENTHESIS declarator CLOSE_PARENTHESIS
    | direct_declarator OPEN_BRACKET constant_expression CLOSE_BRACKET
    | direct_declarator OPEN_BRACKET CLOSE_BRACKET
    | direct_declarator OPEN_PARENTHESIS parameter_type_list CLOSE_PARENTHESIS
    | direct_declarator OPEN_PARENTHESIS identifier_list CLOSE_PARENTHESIS
    | direct_declarator OPEN_PARENTHESIS CLOSE_PARENTHESIS
    ;

pointer:
    OP_MULTIPLY
    | OP_MULTIPLY type_qualifier_list
    | OP_MULTIPLY pointer
    | OP_MULTIPLY type_qualifier_list pointer
    ;

type_qualifier_list:
    type_qualifier
    | type_qualifier_list type_qualifier
    ;

parameter_type_list:
    parameter_list
    ;

parameter_list:
    parameter_declaration
    | parameter_list COMMA parameter_declaration
    ;

parameter_declaration:
    declaration_specifiers declarator
    | declaration_specifiers abstract_declarator
    | declaration_specifiers
    ;

identifier_list:
    IDENTIFIER
    | identifier_list COMMA IDENTIFIER
    ;

initializer:
    assignment_expression
    | OPEN_CURLY_BRACKET initializer_list CLOSE_CURLY_BRACKET
    | OPEN_CURLY_BRACKET initializer_list COMMA CLOSE_CURLY_BRACKET
    ;

initializer_list:
    initializer
    | initializer_list COMMA initializer
    ;

typedef_declaration:
    KEYWORD_TYPEDEF declaration_specifiers init_declarator_list SEMICOLON
    ;

abstract_declarator:
    pointer
    | direct_abstract_declarator
    | pointer direct_abstract_declarator
    ;

direct_abstract_declarator:
    OPEN_PARENTHESIS abstract_declarator CLOSE_PARENTHESIS
    | OPEN_BRACKET CLOSE_BRACKET
    | OPEN_BRACKET constant_expression CLOSE_BRACKET
    | direct_abstract_declarator OPEN_BRACKET CLOSE_BRACKET
    | direct_abstract_declarator OPEN_BRACKET constant_expression CLOSE_BRACKET
    | OPEN_PARENTHESIS CLOSE_PARENTHESIS
    | OPEN_PARENTHESIS parameter_type_list CLOSE_PARENTHESIS
    | direct_abstract_declarator OPEN_PARENTHESIS CLOSE_PARENTHESIS
    | direct_abstract_declarator OPEN_PARENTHESIS parameter_type_list CLOSE_PARENTHESIS
    ;

function_definition:
    declaration_specifiers declarator declaration_list compound_statement
    | declaration_specifiers declarator compound_statement
    | declarator declaration_list compound_statement
    | declarator compound_statement
    ;

declaration_list:
    declaration
    | declaration_list declaration
    ;

statement:
    labeled_statement
    | compound_statement
    | expression_statement
    | selection_statement
    | iteration_statement
    | jump_statement
    ;

labeled_statement:
    IDENTIFIER COLON statement
    | KEYWORD_CASE constant_expression COLON statement
    | KEYWORD_DEFAULT COLON statement
    ;

compound_statement:
    OPEN_CURLY_BRACKET CLOSE_CURLY_BRACKET
    | OPEN_CURLY_BRACKET block_item_list CLOSE_CURLY_BRACKET
    ;

block_item_list:
    block_item
    | block_item_list block_item
    ;

block_item:
    declaration
    | statement
    ;

expression_statement:
    SEMICOLON
    | expression SEMICOLON
    ;

selection_statement:
    KEYWORD_IF OPEN_PARENTHESIS expression CLOSE_PARENTHESIS statement
    | KEYWORD_IF OPEN_PARENTHESIS expression CLOSE_PARENTHESIS statement KEYWORD_ELSE statement
    | KEYWORD_SWITCH OPEN_PARENTHESIS expression CLOSE_PARENTHESIS statement
    ;

iteration_statement:
    KEYWORD_WHILE OPEN_PARENTHESIS expression CLOSE_PARENTHESIS statement
    | KEYWORD_DO statement KEYWORD_WHILE OPEN_PARENTHESIS expression CLOSE_PARENTHESIS SEMICOLON
    | KEYWORD_FOR OPEN_PARENTHESIS expression_statement expression_statement CLOSE_PARENTHESIS statement
    | KEYWORD_FOR OPEN_PARENTHESIS expression_statement expression_statement expression CLOSE_PARENTHESIS statement
    | KEYWORD_FOR OPEN_PARENTHESIS declaration expression_statement CLOSE_PARENTHESIS statement
    | KEYWORD_FOR OPEN_PARENTHESIS declaration expression_statement expression CLOSE_PARENTHESIS statement
    ;

jump_statement:
    KEYWORD_GOTO IDENTIFIER SEMICOLON
    | KEYWORD_CONTINUE SEMICOLON
    | KEYWORD_BREAK SEMICOLON
    | KEYWORD_RETURN SEMICOLON
    | KEYWORD_RETURN expression SEMICOLON
    ;

expression:
    assignment_expression
    | expression COMMA assignment_expression
    ;

assignment_expression:
    conditional_expression
    | unary_expression assignment_operator assignment_expression
    ;

assignment_operator:
    OP_ASSIGN
    | OP_MUL_ASSIGN
    | OP_DIV_ASSIGN
    | OP_MOD_ASSIGN
    | OP_ADD_ASSIGN
    | OP_SUB_ASSIGN
    ;

conditional_expression:
    logical_or_expression
    ;

constant_expression:
    conditional_expression
    ;

logical_or_expression:
    logical_and_expression
    | logical_or_expression OP_LOGICAL_OR logical_and_expression
    ;

logical_and_expression:
    inclusive_or_expression
    | logical_and_expression OP_LOGICAL_AND inclusive_or_expression
    ;

inclusive_or_expression:
    exclusive_or_expression
    | inclusive_or_expression OP_BITWISE_OR exclusive_or_expression
    ;

exclusive_or_expression:
    and_expression
    | exclusive_or_expression OP_BITWISE_XOR and_expression
    ;

and_expression:
    equality_expression
    | and_expression OP_BITWISE_AND equality_expression
    ;

equality_expression:
    relational_expression
    | equality_expression OP_EQUAL relational_expression
    | equality_expression OP_NOT_EQUAL relational_expression
    ;

relational_expression:
    shift_expression
    | relational_expression OP_LESS_THAN shift_expression
    | relational_expression OP_GREATER_THAN shift_expression
    | relational_expression OP_LESS_THAN_EQUAL shift_expression
    | relational_expression OP_GREATER_THAN_EQUAL shift_expression
    ;

shift_expression:
    additive_expression
    | shift_expression OP_LSHIFT additive_expression
    | shift_expression OP_RSHIFT additive_expression
    ;

additive_expression:
    multiplicative_expression
    | additive_expression OP_PLUS multiplicative_expression
    | additive_expression OP_MINUS multiplicative_expression
    ;

multiplicative_expression:
    cast_expression
    | multiplicative_expression OP_MULTIPLY cast_expression
    | multiplicative_expression OP_DIVIDE cast_expression
    | multiplicative_expression OP_MODULO cast_expression
    ;

cast_expression:
    unary_expression
    | OPEN_PARENTHESIS type_name CLOSE_PARENTHESIS cast_expression
    ;

unary_expression:
    postfix_expression
    | OP_INCREMENT unary_expression
    | OP_DECREMENT unary_expression
    | unary_operator cast_expression
    | KEYWORD_SIZEOF unary_expression
    | KEYWORD_SIZEOF OPEN_PARENTHESIS type_name CLOSE_PARENTHESIS
    ;

unary_operator:
    OP_BITWISE_AND
    | OP_MULTIPLY
    | OP_PLUS
    | OP_MINUS %prec UNARY_MINUS
    | OP_BITWISE_NOT
    | OP_LOGICAL_NOT
    ;

postfix_expression:
    primary_expression
    | postfix_expression OPEN_BRACKET expression CLOSE_BRACKET
    | postfix_expression OPEN_PARENTHESIS CLOSE_PARENTHESIS
    | postfix_expression OPEN_PARENTHESIS argument_expression_list CLOSE_PARENTHESIS
    | postfix_expression DOT IDENTIFIER
    | postfix_expression POINTER_ARROW IDENTIFIER
    | postfix_expression OP_INCREMENT
    | postfix_expression OP_DECREMENT
    ;

primary_expression:
    IDENTIFIER
    | constant
    | STRING_LITERAL
    | OPEN_PARENTHESIS expression CLOSE_PARENTHESIS
    ;

argument_expression_list:
    assignment_expression
    | argument_expression_list COMMA assignment_expression
    ;

constant:
    INTEGER_LITERAL
    | FLOAT_LITERAL
    | CHAR_LITERAL
    | KEYWORD_TRUE
    | KEYWORD_FALSE
    ;

type_name:
    specifier_qualifier_list
    | specifier_qualifier_list abstract_declarator
    ;

enum_declaration:
    enum_specifier SEMICOLON
    ;

/* Class-related grammar rules */
class_declaration:
    KEYWORD_CLASS IDENTIFIER OPEN_CURLY_BRACKET class_member_list CLOSE_CURLY_BRACKET SEMICOLON
    | KEYWORD_CLASS IDENTIFIER COLON access_specifier IDENTIFIER OPEN_CURLY_BRACKET class_member_list CLOSE_CURLY_BRACKET SEMICOLON
    ;

class_member_list:
    /* empty */
    | class_member_list class_member
    ;

class_member:
    access_specifier COLON
    | member_declaration
    ;

access_specifier:
    KEYWORD_PUBLIC
    | KEYWORD_PRIVATE
    | KEYWORD_PROTECTED
    ;

member_declaration:
    declaration_specifiers member_declarator_list SEMICOLON
    | declaration_specifiers SEMICOLON
    | function_definition
    ;

member_declarator_list:
    member_declarator
    | member_declarator_list COMMA member_declarator
    ;

member_declarator:
    declarator
    | declarator OP_ASSIGN initializer
    ;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Syntax Error at line %d: %s near '%s'\n", yylineno, s, yytext);
    syntax_errors++;
}
