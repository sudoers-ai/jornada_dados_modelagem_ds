**Dica 2: o que está errado.** A previsão é calculada sobre o CTE `historico`, que vem
direto da `fato_peso_diario` e só tem os dias **em que saiu caminhão**. As "4 últimas
ocorrências" viram as 4 últimas **saídas**, que ficam em média a 7 semanas de distância (às
vezes a 4 meses), e os dias sem caminhão (peso zero) nunca entram na média. Por isso ela
vem alta.
