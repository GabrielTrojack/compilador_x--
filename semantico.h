#ifndef SEMANTICO_H
#define SEMANTICO_H

/* Analise semantica: regras da gramatica de atributos.
 * Os tipos sao textos: "tni", "elboud", "rahc", "gnirts" ou "erro". */

/* Declara a variavel na tabela de simbolos (erro se ja foi declarada) */
void declaraVariavel(char *nome, char *tipo);

/* Devolve o tipo da variavel (erro se nao foi declarada) */
char *tipoDaVariavel(char *nome);

/* Devolve o tipo do resultado de "tipo1 operador tipo2" (erro se os tipos nao combinam).
 * Para o "!" (um operando so), tipo1 e tipo2 recebem o mesmo tipo. */
char *tipoDaOperacao(char *operador, char *tipo1, char *tipo2);

/* Confere se um valor do tipo "tipoValor" pode ser guardado na variavel */
void verificaAtribuicao(char *nome, char *tipoVariavel, char *tipoValor);

#endif
