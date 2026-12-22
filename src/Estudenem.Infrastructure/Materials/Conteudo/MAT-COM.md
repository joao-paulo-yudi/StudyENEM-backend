---
codigo: MAT-COM
titulo: Análise combinatória e princípio da contagem
tipo: conteudo
area: MT
componente: Matemática
unidade: Probabilidade e Estatística
bncc: EM13MAT310
tempo: 10
ordem: 128
resumo: Contar possibilidades com o princípio multiplicativo, permutações, arranjos e combinações.
---

## O que você vai aprender

- Usar o princípio fundamental da contagem.
- Diferenciar arranjos, combinações e permutações.
- Calcular permutações com repetição (anagramas).
- Reconhecer quando a ordem importa.

## A ideia central

A análise combinatória conta possibilidades sem precisar listá-las uma a uma. Quantas senhas, placas, cardápios ou comissões diferentes podem ser formados? A ferramenta central é o **princípio fundamental da contagem**: se uma escolha tem m opções e outra, independente, tem n, juntas têm m × n. Arranjos, combinações e permutações são casos especiais desse princípio. A pergunta decisiva é sempre: **a ordem importa?**

## Conceitos essenciais

### Princípio fundamental da contagem (PFC)

Multiplique o número de opções de cada etapa.

- 3 camisas e 4 calças: 3 × 4 = 12 combinações de roupa.
- Senha de 4 dígitos (0 a 9, com repetição): 10 × 10 × 10 × 10 = 10.000.
- Sem repetição: 10 × 9 × 8 × 7 = 5.040.

### Fatorial

n! = n × (n − 1) × … × 2 × 1. Por definição, 0! = 1. 5! = 120.

### Permutação simples

Ordenar **todos** os n elementos: Pₙ = n!. De quantas formas 5 pessoas podem fazer uma fila? 5! = 120.

### Arranjo (a ordem importa)

Escolher e ordenar p elementos entre n: A = n! ÷ (n − p)!.

Pódio (1º, 2º e 3º) entre 8 corredores: 8 × 7 × 6 = 336.

### Combinação (a ordem não importa)

Escolher p elementos entre n, sem ordem: C = n! ÷ [p! × (n − p)!].

Comissão de 3 pessoas entre 8: 336 ÷ 3! = 336 ÷ 6 = **56**.

A diferença: no pódio, (Ana, Bia, Caio) ≠ (Caio, Bia, Ana); na comissão, são o mesmo grupo.

### Permutação com repetição

Anagramas de uma palavra com letras repetidas: divida pelo fatorial das repetições.

ARARA: 5 letras, A repetido 3 vezes e R repetido 2 vezes: 5! ÷ (3! × 2!) = 120 ÷ 12 = **10**.

### Como decidir

| Pergunta | Ferramenta |
|---|---|
| etapas independentes? | PFC |
| ordenar todos? | permutação |
| escolher e a ordem importa (cargos, posições, senhas)? | arranjo |
| escolher e a ordem não importa (grupos, comissões, mãos de cartas)? | combinação |
| letras repetidas? | permutação com repetição |

## Exemplo resolvido

Uma lanchonete oferece 4 tipos de pão, 5 recheios e 3 molhos. O cliente escolhe 1 pão, 2 recheios diferentes e 1 molho. Quantos sanduíches diferentes são possíveis?

1. Pão: 4 opções.
2. Recheios: 2 entre 5, sem importar a ordem: C = 5 × 4 ÷ 2 = 10.
3. Molho: 3 opções.
4. Total pelo PFC: 4 × 10 × 3 = **120 sanduíches**.

## Como cai no ENEM

- Senhas, placas de veículos e códigos.
- Comissões, equipes e grupos.
- Cardápios e combinações de roupas.
- Anagramas e filas com restrições.
- Base para calcular probabilidades (casos favoráveis e possíveis).

## Erros comuns

- Usar arranjo quando a ordem não importa (ou o contrário).
- Esquecer de dividir pelas repetições nos anagramas.
- Somar possibilidades que deveriam ser multiplicadas.
- Ignorar restrições do enunciado (“não pode começar com zero”).

## Resumo para revisar

| Caso | Fórmula |
|---|---|
| PFC | multiplicar as opções |
| Permutação | n! |
| Arranjo | n! ÷ (n − p)! |
| Combinação | n! ÷ [p!(n − p)!] |
| Anagrama com repetição | n! ÷ (a! b! …) |

> **Dica:** monte as “casinhas” (uma para cada posição) e escreva quantas opções cabem em cada uma. Se a ordem não importar, divida pelo fatorial do número de casinhas escolhidas.

## Pratique

1. Quantos anagramas tem a palavra AMOR?
2. De quantas formas escolher 2 representantes entre 10 alunos?
3. Quantas placas com 3 letras (26 opções) e 4 algarismos existem?

> **Respostas:** 1. 4! = 24. 2. C(10, 2) = 45. 3. 26³ × 10⁴ = 175.760.000.
