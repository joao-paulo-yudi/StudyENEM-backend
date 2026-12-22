---
codigo: MAT-FEL
titulo: Funções exponencial e logarítmica
tipo: conteudo
area: MT
componente: Matemática
unidade: Álgebra
bncc: EM13MAT304, EM13MAT305, EM13MAT403
tempo: 10
ordem: 119
resumo: Reconhecer crescimento e decaimento exponencial (juros, populações, meia-vida) e usar logaritmos para resolvê-los.
---

## O que você vai aprender

- Reconhecer crescimento e decrescimento exponencial.
- Usar a função exponencial em juros, populações e decaimento.
- Entender o logaritmo como a operação inversa da potência.
- Aplicar propriedades dos logaritmos em escalas como pH e Richter.

## A ideia central

Na função exponencial, a grandeza é **multiplicada** pelo mesmo fator a cada período. É o modelo do crescimento de bactérias, da propagação de doenças, dos juros compostos e do decaimento radioativo. O logaritmo responde à pergunta inversa: **“quantas vezes preciso multiplicar para chegar a esse valor?”**. No ENEM, a dificuldade costuma estar em reconhecer o padrão e montar a expressão; as contas são simples, e os logaritmos necessários geralmente vêm no enunciado.

## Conceitos essenciais

### Função exponencial

f(x) = a × bˣ, com b > 0 e b ≠ 1.

- **a:** valor inicial (quando x = 0).
- **b > 1:** crescimento. b = 2 dobra a cada período; b = 1,05 cresce 5% por período.
- **0 < b < 1:** decrescimento. b = 0,5 cai pela metade a cada período.

### Exemplos clássicos

| Situação | Modelo |
|---|---|
| Bactérias que dobram a cada hora | N = N₀ × 2ᵗ |
| Juros compostos de i ao mês | M = C × (1 + i)ᵗ |
| Meia-vida radioativa | m = m₀ × (1/2)ⁿ, com n = t ÷ P (número de meias-vidas) |
| Depreciação de 10% ao ano | V = V₀ × 0,9ᵗ |

### Logaritmo

logₐ b = x significa aˣ = b.

- log₂ 8 = 3, porque 2³ = 8.
- log 1.000 = 3 (base 10, quando a base não aparece).
- logₐ 1 = 0; logₐ a = 1.

### Propriedades

- log (m × n) = log m + log n.
- log (m ÷ n) = log m − log n.
- log mⁿ = n × log m.
- Mudança de base: logₐ b = log b ÷ log a.

### Escalas logarítmicas

- **pH:** pH = −log [H⁺]. Cada unidade a menos de pH significa 10 vezes mais ácido. pH 3 é 100 vezes mais ácido que pH 5.
- **Escala Richter:** cada ponto a mais corresponde a uma amplitude 10 vezes maior.
- **Decibéis:** cada 10 dB a mais equivalem a 10 vezes mais intensidade sonora.

### Usar logaritmos para achar o tempo

Para resolver 2ᵗ = 50, aplique log: t × log 2 = log 50, então t = log 50 ÷ log 2. Com log 2 ≈ 0,30 e log 50 ≈ 1,70, t ≈ 5,7.

## Exemplo resolvido

Uma cidade tem 100 mil habitantes e cresce 2% ao ano. Em quantos anos a população dobra? Use log 2 ≈ 0,301 e log 1,02 ≈ 0,0086.

1. Modelo: P = 100.000 × 1,02ᵗ.
2. Dobrar: 200.000 = 100.000 × 1,02ᵗ → 1,02ᵗ = 2.
3. Aplicando log: t × log 1,02 = log 2.
4. t = 0,301 ÷ 0,0086 ≈ **35 anos**.

## Como cai no ENEM

- Crescimento de populações, contágios e juros compostos.
- Decaimento radioativo e datação por carbono-14.
- Escalas de pH, Richter e decibéis.
- Calcular o tempo necessário para atingir um valor, com logaritmos dados.
- Identificar o gráfico de uma curva exponencial.

## Erros comuns

- Confundir crescimento exponencial (multiplicar) com linear (somar).
- Achar que pH 4 é “um pouco” mais ácido que pH 5 (é 10 vezes).
- Aplicar log (a + b) = log a + log b, que é falso.
- Esquecer que, na meia-vida, o expoente é o número de meias-vidas (t ÷ P).

## Resumo para revisar

| Conceito | Ideia |
|---|---|
| bˣ com b > 1 | crescimento acelerado |
| bˣ com 0 < b < 1 | decrescimento |
| logₐ b = x | aˣ = b |
| log (mn) | log m + log n |
| log mⁿ | n log m |
| 1 unidade de pH | fator 10 |

> **Dica:** se o enunciado fala em “dobra a cada”, “cai pela metade a cada” ou “cresce x% ao período”, o modelo é exponencial. Monte a = valor inicial e b = fator.

## Pratique

1. Uma amostra de 80 g tem meia-vida de 5 anos. Quanto resta após 15 anos?
2. Quanto vale log₃ 81?
3. Quantas vezes uma solução de pH 2 é mais ácida que uma de pH 6?

> **Respostas:** 1. Três meias-vidas: 80 → 40 → 20 → 10 g. 2. 4. 3. 10⁴ = 10.000 vezes.
