#ifndef SEMANTICO_H
#define SEMANTICO_H


/* Declara a variavel na tabela de simbolos e erro se ja foi declarada */
void declaraVariavel(char *nome, char *tipo);

/* Devolve o tipo da variavel e erro se nao foi declarada */
char *tipoDaVariavel(char *nome);

/* Devolve o tipo do resultado de "tipo1 operador tipo2" e erro se os tipos nao combinam */
char *tipoDaOperacao(char *operador, char *tipo1, char *tipo2);

/* Confere se um valor do tipo "tipoValor" pode ser guardado na variavel */
void verificaAtribuicao(char *nome, char *tipoVariavel, char *tipoValor);

#endif
