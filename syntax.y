%{
    #include <stdio.h>
    #include <stdlib.h>
    #include <string.h>
    #include "arvoresintatica.h"
    #include "tabelasimbolos.h"
    #include "tabelareservadas.h"
    #include "semantico.h"

    int yylex(void);
    int yyerror(const char *s);
    void imprime();          /* lista de tokens (listaencadeada.c, incluida no lexico) */

    extern FILE *yyin;
    extern char *yytext;
    extern int linha;

    AS* raiz = NULL;

    /* Cria o no de uma operacao e calcula o atributo sintetizado tipo */
    AS* criaOperacao(char *operador, AS* esquerda, AS* direita) {
        AS* no = criaAS("op", operador, 0);
        insereFilhoAS(no, esquerda);
        insereFilhoAS(no, direita);
        no->tipo = tipoDaOperacao(operador, esquerda->tipo, direita->tipo);
        return no;
    }

    /* Declara um item da lista (x ou x = expressao) com o tipo herdado da declaracao */
    void declaraItem(AS* item, char *tipoHerdado) {
        item->tipo = tipoHerdado;
        if (item->filhos != NULL) {   /* tem inicializacao */
            verificaAtribuicao(item->valorString, tipoHerdado, item->filhos->filhoAs->tipo);
        }
        declaraVariavel(item->valorString, tipoHerdado);
    }
%}

%union {
    char *str;          /* lexema e atributo tipo */
    struct AS *no;      /* no da arvore sintatica */
}

/* Palavras reservadas */
%token TNI RAHC ELBOUD GNIRTS NIAM
%token FI ESLE ELIHW OD ROF
%token TUOC NIC NRUTER EDULCNI

/* Identificadores e literais */
%token <str> IDENTIFICADOR INTEIRO REAL STRING

/* Operadores */
%token SOMA SUBTRACAO MULTIPLICACAO DIVISAO RESTO
%token ATRIBUICAO
%token <str> RELACIONAL
%token E_LOGICO OU_LOGICO NEGACAO
%token SAIDA ENTRADA

/* Separadores */
%token ABRE_PARENTESES FECHA_PARENTESES ABRE_CHAVES FECHA_CHAVES PONTO_VIRGULA VIRGULA CERQUILHA

%type <str> tipo
%type <no> bibliotecas comandos comando bloco declaracao lista_ids item atribuicao expressao

/* Precedencia (da menor para a maior) */
%left OU_LOGICO
%left E_LOGICO
%left RELACIONAL
%left SOMA SUBTRACAO
%left MULTIPLICACAO DIVISAO RESTO
%right NEGACAO

%%

programa:
    bibliotecas TNI NIAM ABRE_CHAVES comandos FECHA_CHAVES
        { raiz = criaAS("programa", NULL, 0); insereFilhoAS(raiz, $1); insereFilhoAS(raiz, $5); }
    ;

/* Inclusao de bibliotecas: #edulcni "maertsoi" */
bibliotecas:
    /* vazio */                                 { $$ = criaAS("bibliotecas", NULL, 0); }
    | bibliotecas CERQUILHA EDULCNI STRING      { $$ = $1; insereFilhoAS($$, criaAS("edulcni", $4, 0)); }
    ;

comandos:
    /* vazio */             { $$ = criaAS("comandos", NULL, 0); }
    | comandos comando      { $$ = $1; insereFilhoAS($$, $2); }
    ;

comando:
    declaracao PONTO_VIRGULA        { $$ = $1; }
    | atribuicao PONTO_VIRGULA      { $$ = $1; }
    | FI ABRE_PARENTESES expressao FECHA_PARENTESES bloco
        { $$ = criaAS("fi", NULL, 0); insereFilhoAS($$, $3); insereFilhoAS($$, $5); }
    | FI ABRE_PARENTESES expressao FECHA_PARENTESES bloco ESLE bloco
        { $$ = criaAS("fi", NULL, 0); insereFilhoAS($$, $3); insereFilhoAS($$, $5);
          AS* senao = criaAS("esle", NULL, 0); insereFilhoAS(senao, $7); insereFilhoAS($$, senao); }
    | ELIHW ABRE_PARENTESES expressao FECHA_PARENTESES bloco
        { $$ = criaAS("elihw", NULL, 0); insereFilhoAS($$, $3); insereFilhoAS($$, $5); }
    | OD bloco ELIHW ABRE_PARENTESES expressao FECHA_PARENTESES PONTO_VIRGULA
        { $$ = criaAS("od", NULL, 0); insereFilhoAS($$, $2); insereFilhoAS($$, $5); }
    | ROF ABRE_PARENTESES atribuicao PONTO_VIRGULA expressao PONTO_VIRGULA atribuicao FECHA_PARENTESES bloco
        { $$ = criaAS("rof", NULL, 0); insereFilhoAS($$, $3); insereFilhoAS($$, $5);
          insereFilhoAS($$, $7); insereFilhoAS($$, $9); }
    | TUOC SAIDA expressao PONTO_VIRGULA
        { $$ = criaAS("tuoc", NULL, 0); insereFilhoAS($$, $3); }
    | NIC ENTRADA IDENTIFICADOR PONTO_VIRGULA
        { $$ = criaAS("nic", NULL, 0);
          AS* id = criaAS("id", $3, 0); id->tipo = tipoDaVariavel($3); insereFilhoAS($$, id); }
    | NRUTER expressao PONTO_VIRGULA
        { $$ = criaAS("nruter", NULL, 0); insereFilhoAS($$, $2); }
    | error PONTO_VIRGULA           { yyerrok; $$ = NULL; }   /* pula o comando com erro */
    ;

bloco:
    ABRE_CHAVES comandos FECHA_CHAVES   { $$ = $2; }
    ;

/* Declaracao: o tipo e HERDADO por cada item da lista ($<str>0 = tipo) */
declaracao:
    tipo lista_ids      { $$ = $2; $$->tipo = $1; }
    ;

tipo:
    TNI         { $$ = "tni"; }
    | RAHC      { $$ = "rahc"; }
    | ELBOUD    { $$ = "elboud"; }
    | GNIRTS    { $$ = "gnirts"; }
    ;

lista_ids:
    item                        { declaraItem($1, $<str>0); $$ = criaAS("declaracao", NULL, 0); insereFilhoAS($$, $1); }
    | lista_ids VIRGULA item    { declaraItem($3, $<str>0); $$ = $1; insereFilhoAS($$, $3); }
    ;

item:
    IDENTIFICADOR                           { $$ = criaAS("id", $1, 0); }
    | IDENTIFICADOR ATRIBUICAO expressao    { $$ = criaAS("id", $1, 0); insereFilhoAS($$, $3); }
    ;

atribuicao:
    IDENTIFICADOR ATRIBUICAO expressao
        { AS* id = criaAS("id", $1, 0);
          id->tipo = tipoDaVariavel($1);
          verificaAtribuicao($1, id->tipo, $3->tipo);
          $$ = criaAS("atribuicao", NULL, 0); insereFilhoAS($$, id); insereFilhoAS($$, $3); }
    ;

/* Expressoes: o tipo e SINTETIZADO a partir dos operandos */
expressao:
    expressao SOMA expressao                { $$ = criaOperacao("+", $1, $3); }
    | expressao SUBTRACAO expressao         { $$ = criaOperacao("-", $1, $3); }
    | expressao MULTIPLICACAO expressao     { $$ = criaOperacao("*", $1, $3); }
    | expressao DIVISAO expressao           { $$ = criaOperacao("/", $1, $3); }
    | expressao RESTO expressao             { $$ = criaOperacao("%", $1, $3); }
    | expressao RELACIONAL expressao        { $$ = criaOperacao($2, $1, $3); }
    | expressao E_LOGICO expressao          { $$ = criaOperacao("&&", $1, $3); }
    | expressao OU_LOGICO expressao         { $$ = criaOperacao("||", $1, $3); }
    | NEGACAO expressao
        { $$ = criaAS("op", "!", 0); insereFilhoAS($$, $2); $$->tipo = tipoDaOperacao("!", $2->tipo, $2->tipo); }
    | ABRE_PARENTESES expressao FECHA_PARENTESES    { $$ = $2; }
    | IDENTIFICADOR     { $$ = criaAS("id", $1, 0); $$->tipo = tipoDaVariavel($1); }
    | INTEIRO           { $$ = criaAS("num", $1, 0); $$->tipo = "tni"; }
    | REAL              { $$ = criaAS("num", $1, 0); $$->tipo = "elboud"; }
    | STRING            { $$ = criaAS("texto", $1, 0); $$->tipo = "gnirts"; }
    ;
%%

int yywrap(){
    return 1;
}

int main(void) {
    printf("Digite o nome do arquivo para se abrir (ex: fonte1.txt): ");
    char nome[100];
    scanf("%s", nome);

    yyin = fopen(nome, "r");
    if (yyin == NULL) {
        printf("Nao foi possivel abrir o arquivo\n");
        return 0;
    }

    printf("\n===== ERROS =====\n");
    yyparse();

    printf("\n===== TOKENS =====\n");
    imprime();

    printf("\n===== TABELA DE SIMBOLOS =====\n");
    imprimeTabelaSimbolos();

    printf("\n===== PALAVRAS RESERVADAS =====\n");
    imprimeReservadas();

    char nomeArvore[120];
    sprintf(nomeArvore, "arvores_%s", nome);   /* ex.: fonte1.txt -> arvores_fonte1.txt */
    FILE *out = fopen(nomeArvore, "w");
    FilhosNoAnterior *niveisAnteriores = NULL;
    imprimeAS(raiz, &niveisAnteriores, out);
    fclose(out);
    printf("\nArvore sintatica salva em %s\n", nomeArvore);

    return 0;
}

int yyerror(const char *s) {
    printf("ERRO SINTATICO: linha %d (proximo a '%s')\n", linha, yytext);
    return 0;
}
