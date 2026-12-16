**Dica 2: o que está errado.** A `fato_peso_diario` só tem linha quando saiu
caminhão. O `JOIN` traz só o que existe; para ter todos os dias, a lista de dias precisa
vir de outro lugar: da `public.dim_tempo`, cruzada com as transportadoras.
