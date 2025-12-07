/*
    File:    calc.l
    Author:  Joseph Thomas
    Date:    12/7/25
    Section: 03
    E-mail:  josepht5@umbc.edu
    Description:
            Lexical analyzer for 331 Calculator using Flex.
*/

%{
#include "y.tab.h"
#include <math.h>
#include <stdio.h>
#include <stdlib.h>

struct symtab *symlook();
%}

D     [0-9]
A     [a-zA-Z]
AD    [a-zA-Z0-9]

%%

"=="        { return EQ; }

({D}+|({D}*\.{D}+)([eE][-+]?{D}+)?) {yylval.dval = atof(yytext); return NUMBER;}

{A}{AD}*                            {struct symtab *sp = symlook(yytext); yylval.symp = sp; return NAME;}

[ \t]  ;

\n    |
.     return yytext[0];

%%