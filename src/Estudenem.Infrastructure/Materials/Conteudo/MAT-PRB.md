---
codigo: MAT-PRB
titulo: Probabilidade
tipo: conteudo
area: MT
componente: Matemática
unidade: Probabilidade e Estatística
bncc: EM13MAT106, EM13MAT311, EM13MAT312, EM13MAT511
tempo: 10
ordem: 127
resumo: Descrever o espaço amostral e calcular probabilidades de eventos simples, complementares, sucessivos e condicionais.
---

## O que você vai aprender

- Calcular probabilidades em espaços amostrais equiprováveis.
- Usar as regras do “e” (multiplicação) e do “ou” (adição).
- Trabalhar com eventos complementares e probabilidade condicional.
- Interpretar probabilidades em contextos de saúde, jogos e genética.

## A ideia central

Probabilidade mede a chance de algo acontecer, de 0 (impossível) a 1 (certo), ou de 0% a 100%. A ideia básica é contar: **casos favoráveis ÷ casos possíveis**, quando todos os casos têm a mesma chance. No ENEM, a probabilidade aparece em sorteios, exames médicos, genética, controle de qualidade e jogos. A dificuldade está em definir corretamente o espaço amostral e em perceber se os eventos são do tipo “e” ou “ou”.

## Conceitos essenciais

### Definição clássica

P(A) = número de casos favoráveis ÷ número de casos possíveis.

Exemplo: no lançamento de um dado, P(número par) = 3/6 = 1/2.

### Evento complementar

P(não A) = 1 − P(A). Muito útil quando a pergunta tem “pelo menos um”.

Probabilidade de sair pelo menos uma cara em 3 lançamentos de moeda: 1 − P(nenhuma cara) = 1 − (1/2)³ = 1 − 1/8 = **7/8**.

### Regra do “e” (eventos independentes)

P(A e B) = P(A) × P(B), quando um não interfere no outro.

Dois dados: P(seis no primeiro e seis no segundo) = 1/6 × 1/6 = 1/36.

### Regra do “ou”

P(A ou B) = P(A) + P(B) − P(A e B).

Se A e B não podem ocorrer juntos (mutuamente exclusivos), basta somar.

### Probabilidade condicional

P(A | B) = P(A e B) ÷ P(B): a chance de A **sabendo que** B ocorreu. O espaço amostral se reduz a B.

Exemplo: numa turma de 40 alunos, 25 são meninas e 10 delas usam óculos. Sorteada uma menina, a chance de usar óculos é 10/25 = 40%.

### Com e sem reposição

- **Com reposição:** as probabilidades não mudam entre as retiradas.
- **Sem reposição:** o total diminui a cada retirada. Retirar 2 bolas vermelhas de uma urna com 3 vermelhas e 2 azuis, sem reposição: 3/5 × 2/4 = 6/20 = 3/10.

## Exemplo resolvido

Um teste detecta uma doença em 90% dos doentes. Numa população, 2% têm a doença. Qual a probabilidade de uma pessoa sorteada ser doente **e** ter teste positivo?

1. P(doente) = 0,02.
2. P(positivo | doente) = 0,90.
3. P(doente e positivo) = 0,02 × 0,90 = 0,018 = **1,8%**.

Repare: mesmo um teste bom não significa que quase todo positivo seja doente; isso depende também dos falsos positivos entre os saudáveis, que são muitos numa população grande.

## Como cai no ENEM

- Sorteios, rifas e loterias.
- Genética: probabilidade de um filho ter certa característica.
- Exames médicos e eficácia de vacinas.
- Escolher a opção com maior chance de vitória num jogo.
- Probabilidade condicional a partir de tabelas.

## Erros comuns

- Somar quando deveria multiplicar (e vice-versa).
- Esquecer de reduzir o total nas retiradas sem reposição.
- Não usar o complementar em “pelo menos um”.
- Contar casos que não são equiprováveis (soma de dois dados: 7 é mais provável que 2).

## Resumo para revisar

| Situação | Regra |
|---|---|
| básico | favoráveis ÷ possíveis |
| “e”, independentes | multiplicar |
| “ou”, exclusivos | somar |
| “pelo menos um” | 1 − P(nenhum) |
| “sabendo que” | reduzir o espaço amostral |

> **Dica:** em probabilidade condicional, risque mentalmente tudo o que está fora da condição e recalcule a fração só com o que sobrou.

## Pratique

1. Qual a probabilidade de sair soma 7 no lançamento de dois dados?
2. Uma urna tem 4 bolas brancas e 6 pretas. Retiram-se duas, sem reposição. Qual a chance de ambas serem brancas?
3. A chance de chover num dia é 30%. Qual a chance de não chover?

> **Respostas:** 1. 6/36 = 1/6. 2. 4/10 × 3/9 = 12/90 = 2/15. 3. 70%.
