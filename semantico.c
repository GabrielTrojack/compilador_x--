#include <stdio.h>
#include <string.h>
#include "semantico.h"
#include "tabelasimbolos.h"

extern int linha;   /* linha atual, mantida pelo analisador lexico */

static int ehNumerico(char *tipo) {
    return strcmp(tipo, "tni") == 0 || strcmp(tipo, "elboud") == 0;
}

/* "erro" e aceito em tudo para nao repetir um erro que ja foi mostrado */
static int tiposCompativeis(char *destino, char *origem) {
    if (strcmp(destino, "erro") == 0 || strcmp(origem, "erro") == 0) return 1;
    if (strcmp(destino, origem) == 0) return 1;
    return ehNumerico(destino) && ehNumerico(origem);
}

void declaraVariavel(char *nome, char *tipo) {
    Simbolo *simbolo = buscaSimbolo(nome);

    /* tipo "-" = o lexico viu o nome, mas ele ainda nao foi declarado */
    if (simbolo != NULL && strcmp(simbolo->tipo, "-") != 0) {
        printf("ERRO SEMANTICO: Variavel '%s' ja foi declarada linha %d\n", nome, linha);
        return;
    }
    atualizaSimbolo(nome, "variavel", tipo);
}

char *tipoDaVariavel(char *nome) {
    Simbolo *simbolo = buscaSimbolo(nome);

    if (simbolo == NULL || strcmp(simbolo->tipo, "-") == 0) {
        printf("ERRO SEMANTICO: Variavel '%s' nao declarada linha %d\n", nome, linha);
        return "erro";
    }
    return simbolo->tipo;
}

char *tipoDaOperacao(char *operador, char *tipo1, char *tipo2) {
    int logico = strcmp(operador, "&&") == 0 || strcmp(operador, "||") == 0 || strcmp(operador, "!") == 0;
    int relacional = !logico && strchr("<>=!", operador[0]) != NULL;

    if (strcmp(tipo1, "erro") == 0 || strcmp(tipo2, "erro") == 0) return "erro";

    if (ehNumerico(tipo1) && ehNumerico(tipo2)) {
        if (relacional || logico) return "tni";   /* verdadeiro/falso vira tni, como em C */
        if (strcmp(tipo1, "elboud") == 0 || strcmp(tipo2, "elboud") == 0) return "elboud";
        return "tni";
    }
    if (!logico && strcmp(tipo1, tipo2) == 0 && (relacional || strcmp(operador, "+") == 0)) {
        return relacional ? "tni" : tipo1;   /* comparacao ou concatenacao de gnirts */
    }

    printf("ERRO SEMANTICO: Tipos incompativeis (%s %s %s) linha %d\n", tipo1, operador, tipo2, linha);
    return "erro";
}

void verificaAtribuicao(char *nome, char *tipoVariavel, char *tipoValor) {
    if (!tiposCompativeis(tipoVariavel, tipoValor)) {
        printf("ERRO SEMANTICO: Tipos incompativeis, '%s' e %s e recebeu %s linha %d\n",
               nome, tipoVariavel, tipoValor, linha);
    }
}
