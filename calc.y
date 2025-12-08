/*
    File:    calc.y
    Author:  Joseph Thomas
    Date:    12/7/25
    Section: 03
    E-mail:  josepht5@umbc.edu
    Description:
      A Yacc grammar for a simple calculator using infix notation.
*/``

%{ 
#include "calc.h"
#include <string.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

/************************************************************************
* Defines a yacc grammar for a simple calculator using infix
* notation.  WHen executed, the calculator enters a loop in
* which it prints the prompt >>, reads a toplevel expression
* terminated by a newline, and prints its value.  Operators
* include +, -, *, and = (assignment). Note that all
* expressions return values, even assignment.  Parentheses
* can be used to override operator precedence and
* associativity rules. Based on zcalc by ruiz@capsl.udel.edu
************************************************************************/
int yylex();
int yyparse();

%}
 
/*
  Th union directive specifies the collection of types our grammar
  deals with -- just doubles and pointers to symbol table entries.
*/

%union {
  double dval;
  struct symtab *symp;
  }

/*
  Declare the token types and any associated value types.
*/

%token <symp> NAME
%token <dval> NUMBER

%token EQ

/* The folowing declarations specify the precedence and associativity
   of our operators. The operators -, +, * and / to be left
   associative, and UMINUS to be
   non-associative (since it is a unary operator). The '=' operator
   has the lowest precedence and UMINUS the highest.
*/

%right '='	/*lowest precedence*/
%left '&' '|'
%left EQ
%left '<' '>'

%left '-' '+'
%left '*' '/'
%nonassoc UMINUS     /* highest precedence */

/*
  Declare the type of expression to be a dval (double).
*/

%type <dval> expr

%%

/* 
  Here are our grammar rules.  a session is a sequence of lines.  A
  toplevel is just an expr (print its value followed by two
  newlines and the prompt >>) or a '? (print help) or a '.' (exit).
  An expr can be a number, name, the sum of two exprs, ...
 */

session: /* empty */
         |session toplevel '\n'
	 |session error
;

toplevel: expr     { printf("%g\n\n>> ", $1); }
          | '?'    { printHelp(); printf("\n>> "); }
          | '.'    { printf("Exiting 331 calc\n"); exit(1); }
;

expr:  NUMBER                  { $$ = $1; }
       | NAME                  { $$ = $1->value; }
       | NAME '=' expr         { $1->value = $3; $$ = $3; }
       | expr '+' expr         { $$ = $1 + $3; }
       | expr '-' expr         { $$ = $1 - $3; }
       | expr '*' expr         { $$ = $1 * $3; }
       | expr '/' expr         { $$ = $1 / $3; }

       | expr '>' expr         { $$ = ($1 > $3) ? 1 : 0; }
       | expr '<' expr         { $$ = ($1 < $3) ? 1 : 0; }
       | expr EQ expr          { $$ = ($1 == $3) ? 1 : 0; }
       | expr '&' expr         { $$ = ($1 && $3) ? 1 : 0; }
       | expr '|' expr         { $$ = ($1 || $3) ? 1 : 0; }

       | '-' expr %prec UMINUS { $$ = -$2; }
       | '(' expr ')'          { $$ = $2; }
;

%%

struct symtab *
symlook(s)
char *s;
{
   char *p;
   struct symtab *sp;

   for(sp = symtab; sp < &symtab[SYMBOLTABLESIZE]; sp++) {

     if (sp->name && !strcmp(sp->name, s))
       return sp;

     if (!sp->name) {
       sp->name = strdup(s);
       return sp;
       }
   }

   yyerror("The symbol table is full, sorry...\n");
   exit(1);
}

void printHelp() 
{ /* print calculator help and return */
  printf("Enter an expression in infix notation followed by a newline.\n");
  printf("Operators include +, -, *, /, and =.\n");
  printf("You can assign a variable using the =\n");
  printf("operator. Type . to exit.\n");
}

void yyerror(char *msg)	/* yacc error function */
{
  printf("%s \n" , msg);  
}

int yywrap(){return 1;}

int main()
{ /* print herald and call parser */
  printf("331 Calculator\n(type ? for help and . to exit)\n\n>> ");
  yyparse();
  return 0;
}
