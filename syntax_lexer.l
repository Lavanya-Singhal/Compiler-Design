
%{
    #include <stdio.h>
    #include <string.h>
    #include <limits.h>
    #include <stdlib.h>
    #include "tokens.h"
    #include "grammar.tab.h"

    // Counter for errors
    int num_errors = 0;

    // Declare external variables
    extern char* yytext;
    extern int yylineno;
    extern FILE* yyin;
    extern YYSTYPE yylval;

    // Function to print token and return token type
    int print_and_return_token(int token_type, const char* token_name) {
        printf("%-25s %s\n", yytext, token_name);
        return token_type;
    }

    // Helper function to check integer overflow
    int check_integer_overflow(const char* str) {
        char* endptr;
        long val = strtol(str, &endptr, 10);
        return (val > INT_MAX || val < INT_MIN || *endptr != '\0');
    }

    // Helper function to check identifier length
    int check_identifier_length(const char* str) {
        return strlen(str) > 255; // Common limit for identifiers
    }
%}

%option yylineno
%option noyywrap

%x COMMENT_STATE

DIGIT [0-9]
LETTER [a-zA-Z_]
IDENTIFIER {LETTER}({LETTER}|{DIGIT})*
INTEGER_LITERAL {DIGIT}+
CHAR_LITERAL '(\\.|[^'\\])'
EXPONENTIAL_PART [eE][+-]?{DIGIT}+
FLOAT_LITERAL ({DIGIT}+\.{DIGIT}*{EXPONENTIAL_PART}?|\.{DIGIT}+{EXPONENTIAL_PART}?|{DIGIT}+{EXPONENTIAL_PART})
STRING_LITERAL \"(\\.|[^\"\\])*\"
WHITESPACE [ \t\r]+
NEWLINE \n

INVALID_IDENTIFIER_START {DIGIT}({LETTER}|{DIGIT})*
INVALID_NUMBER {DIGIT}+[a-zA-Z_]+{DIGIT}*
INVALID_CHAR_IN_NUMBER {DIGIT}+[$@#%&*!^~`]({DIGIT}|[a-zA-Z_])*

%%

{WHITESPACE}    { /* Ignore */ }
{NEWLINE}       { /* yylineno is automatically incremented by flex */ }

"/*"                            { BEGIN(COMMENT_STATE); }
<COMMENT_STATE>"*/"             { BEGIN(INITIAL); }
<COMMENT_STATE>.                { /* Ignore everything inside the comment state */ }
<COMMENT_STATE>\n               { /* Also ignore newlines inside the comment */ }
<COMMENT_STATE><<EOF>>          {
    fprintf(stderr, "Lexical Error at line %d: Unterminated multi-line comment\n", yylineno);
    num_errors++;
}

"//"[^\n]*                      { /* Ignore single-line comments */ }

^"#"[^\n]*                      { return print_and_return_token(PREPROCESSOR_DIRECTIVE, "PREPROCESSOR_DIRECTIVE"); }

"int"           { return print_and_return_token(KEYWORD_INT, "KEYWORD_INT"); }
"char"          { return print_and_return_token(KEYWORD_CHAR, "KEYWORD_CHAR"); }
"float"         { return print_and_return_token(KEYWORD_FLOAT, "KEYWORD_FLOAT"); }
"double"        { return print_and_return_token(KEYWORD_DOUBLE, "KEYWORD_DOUBLE"); }
"void"          { return print_and_return_token(KEYWORD_VOID, "KEYWORD_VOID"); }
"if"            { return print_and_return_token(KEYWORD_IF, "KEYWORD_IF"); }
"else"          { return print_and_return_token(KEYWORD_ELSE, "KEYWORD_ELSE"); }
"for"           { return print_and_return_token(KEYWORD_FOR, "KEYWORD_FOR"); }
"while"         { return print_and_return_token(KEYWORD_WHILE, "KEYWORD_WHILE"); }
"return"        { return print_and_return_token(KEYWORD_RETURN, "KEYWORD_RETURN"); }
"break"         { return print_and_return_token(KEYWORD_BREAK, "KEYWORD_BREAK"); }
"continue"      { return print_and_return_token(KEYWORD_CONTINUE, "KEYWORD_CONTINUE"); }
"do"            { return print_and_return_token(KEYWORD_DO, "KEYWORD_DO"); }
"switch"        { return print_and_return_token(KEYWORD_SWITCH, "KEYWORD_SWITCH"); }
"case"          { return print_and_return_token(KEYWORD_CASE, "KEYWORD_CASE"); }
"default"       { return print_and_return_token(KEYWORD_DEFAULT, "KEYWORD_DEFAULT"); }
"goto"          { return print_and_return_token(KEYWORD_GOTO, "KEYWORD_GOTO"); }
"enum"          { return print_and_return_token(KEYWORD_ENUM, "KEYWORD_ENUM"); }
"struct"        { return print_and_return_token(KEYWORD_STRUCT, "KEYWORD_STRUCT"); }
"union"         { return print_and_return_token(KEYWORD_UNION, "KEYWORD_UNION"); }
"typedef"       { return print_and_return_token(KEYWORD_TYPEDEF, "KEYWORD_TYPEDEF"); }
"static"        { return print_and_return_token(KEYWORD_STATIC, "KEYWORD_STATIC"); }
"auto"          { return print_and_return_token(KEYWORD_AUTO, "KEYWORD_AUTO"); }
"const"         { return print_and_return_token(KEYWORD_CONST, "KEYWORD_CONST"); }
"sizeof"        { return print_and_return_token(KEYWORD_SIZEOF, "KEYWORD_SIZEOF"); }
"class"         { return print_and_return_token(KEYWORD_CLASS, "KEYWORD_CLASS"); }
"public"        { return print_and_return_token(KEYWORD_PUBLIC, "KEYWORD_PUBLIC"); }
"private"       { return print_and_return_token(KEYWORD_PRIVATE, "KEYWORD_PRIVATE"); }
"protected"     { return print_and_return_token(KEYWORD_PROTECTED, "KEYWORD_PROTECTED"); }
"new"           { return print_and_return_token(KEYWORD_NEW, "KEYWORD_NEW"); }
"delete"        { return print_and_return_token(KEYWORD_DELETE, "KEYWORD_DELETE"); }
"using"         { return print_and_return_token(KEYWORD_USING, "KEYWORD_USING"); }
"namespace"     { return print_and_return_token(KEYWORD_NAMESPACE, "KEYWORD_NAMESPACE"); }
"bool"          { return print_and_return_token(KEYWORD_BOOL, "KEYWORD_BOOL"); }
"long"          { return print_and_return_token(KEYWORD_LONG, "KEYWORD_LONG"); }
"true"          { return print_and_return_token(KEYWORD_TRUE, "KEYWORD_TRUE"); }
"false"         { return print_and_return_token(KEYWORD_FALSE, "KEYWORD_FALSE"); }

{INTEGER_LITERAL}               { 
    if (check_integer_overflow(yytext)) {
        fprintf(stderr, "Lexical Error at line %d: Integer constant '%s' exceeds maximum value\n", yylineno, yytext);
        num_errors++;
        return ERROR_TOKEN;
    }
    yylval.number = atoi(yytext);
    return print_and_return_token(INTEGER_LITERAL, "INTEGER_LITERAL"); 
}
{FLOAT_LITERAL}                 { 
    yylval.floatval = atof(yytext);
    return print_and_return_token(FLOAT_LITERAL, "FLOAT_LITERAL"); 
}
{CHAR_LITERAL}                  { 
    yylval.character = yytext[1];
    return print_and_return_token(CHAR_LITERAL, "CHAR_LITERAL"); 
}
{STRING_LITERAL}                { 
    yylval.string = strdup(yytext);
    return print_and_return_token(STRING_LITERAL, "STRING_LITERAL"); 
}
\"([^\"\\\\]|\\\\.)*$            {
    fprintf(stderr, "Lexical Error at line %d: Unterminated string literal\n", yylineno);
    num_errors++;
    return ERROR_TOKEN;
}
'[^']*$                         {
    fprintf(stderr, "Lexical Error at line %d: Unterminated character literal\n", yylineno);
    num_errors++;
    return ERROR_TOKEN;
}

{INVALID_IDENTIFIER_START}      {
    fprintf(stderr, "Lexical Error at line %d: Invalid identifier '%s' - identifiers cannot start with a digit\n", yylineno, yytext);
    num_errors++;
    return ERROR_TOKEN;
}

{INVALID_NUMBER}                {
    fprintf(stderr, "Lexical Error at line %d: Invalid numeric constant '%s' - contains alphabetic characters\n", yylineno, yytext);
    num_errors++;
    return ERROR_TOKEN;
}

{INVALID_CHAR_IN_NUMBER}        {
    fprintf(stderr, "Lexical Error at line %d: Invalid numeric constant '%s' - contains illegal characters\n", yylineno, yytext);
    num_errors++;
    return ERROR_TOKEN;
}

{IDENTIFIER}                    { 
    if (check_identifier_length(yytext)) {
        fprintf(stderr, "Lexical Error at line %d: Identifier '%s' exceeds maximum length (255 characters)\n", yylineno, yytext);
        num_errors++;
        return ERROR_TOKEN;
    }
    yylval.string = strdup(yytext);
    return print_and_return_token(IDENTIFIER, "IDENTIFIER"); 
}

"++"            { return print_and_return_token(OP_INCREMENT, "OP_INCREMENT"); }
"--"            { return print_and_return_token(OP_DECREMENT, "OP_DECREMENT"); }
"->"            { return print_and_return_token(POINTER_ARROW, "POINTER_ARROW"); }
"+"             { return print_and_return_token(OP_PLUS, "OP_PLUS"); }
"-"             { return print_and_return_token(OP_MINUS, "OP_MINUS"); }
"*"             { return print_and_return_token(OP_MULTIPLY, "OP_MULTIPLY"); }
"/"             { return print_and_return_token(OP_DIVIDE, "OP_DIVIDE"); }
"%"             { return print_and_return_token(OP_MODULO, "OP_MODULO"); }
"+="            { return print_and_return_token(OP_ADD_ASSIGN, "OP_ADD_ASSIGN"); }
"-="            { return print_and_return_token(OP_SUB_ASSIGN, "OP_SUB_ASSIGN"); }
"*="            { return print_and_return_token(OP_MUL_ASSIGN, "OP_MUL_ASSIGN"); }
"/="            { return print_and_return_token(OP_DIV_ASSIGN, "OP_DIV_ASSIGN"); }
"%="            { return print_and_return_token(OP_MOD_ASSIGN, "OP_MOD_ASSIGN"); }
"=="            { return print_and_return_token(OP_EQUAL, "OP_EQUAL"); }
"!="            { return print_and_return_token(OP_NOT_EQUAL, "OP_NOT_EQUAL"); }
"<="            { return print_and_return_token(OP_LESS_THAN_EQUAL, "OP_LESS_THAN_EQUAL"); }
">="            { return print_and_return_token(OP_GREATER_THAN_EQUAL, "OP_GREATER_THAN_EQUAL"); }
"<"             { return print_and_return_token(OP_LESS_THAN, "OP_LESS_THAN"); }
">"             { return print_and_return_token(OP_GREATER_THAN, "OP_GREATER_THAN"); }
"&&"            { return print_and_return_token(OP_LOGICAL_AND, "OP_LOGICAL_AND"); }
"||"            { return print_and_return_token(OP_LOGICAL_OR, "OP_LOGICAL_OR"); }
"!"             { return print_and_return_token(OP_LOGICAL_NOT, "OP_LOGICAL_NOT"); }
"&"             { return print_and_return_token(OP_BITWISE_AND, "OP_BITWISE_AND"); }
"|"             { return print_and_return_token(OP_BITWISE_OR, "OP_BITWISE_OR"); }
"^"             { return print_and_return_token(OP_BITWISE_XOR, "OP_BITWISE_XOR"); }
"~"             { return print_and_return_token(OP_BITWISE_NOT, "OP_BITWISE_NOT"); }
"<<"            { return print_and_return_token(OP_LSHIFT, "OP_LSHIFT"); }
">>"            { return print_and_return_token(OP_RSHIFT, "OP_RSHIFT"); }
"="             { return print_and_return_token(OP_ASSIGN, "OP_ASSIGN"); }

";"             { return print_and_return_token(SEMICOLON, "SEMICOLON"); }
","             { return print_and_return_token(COMMA, "COMMA"); }
"("             { return print_and_return_token(OPEN_PARENTHESIS, "OPEN_PARENTHESIS"); }
")"             { return print_and_return_token(CLOSE_PARENTHESIS, "CLOSE_PARENTHESIS"); }
"{"             { return print_and_return_token(OPEN_CURLY_BRACKET, "OPEN_CURLY_BRACKET"); }
"}"             { return print_and_return_token(CLOSE_CURLY_BRACKET, "CLOSE_CURLY_BRACKET"); }
"["             { return print_and_return_token(OPEN_BRACKET, "OPEN_BRACKET"); }
"]"             { return print_and_return_token(CLOSE_BRACKET, "CLOSE_BRACKET"); }
":"             { return print_and_return_token(COLON, "COLON"); }
"."             { return print_and_return_token(DOT, "DOT"); }

[$@#`\\]           { 
    fprintf(stderr, "Lexical Error at line %d: Illegal character '%s'\n", yylineno, yytext);
    num_errors++;
    return ERROR_TOKEN;
}

.               { 
    fprintf(stderr, "Lexical Error at line %d: Invalid token '%s'\n", yylineno, yytext);
    num_errors++;
    return ERROR_TOKEN;
}

%%
