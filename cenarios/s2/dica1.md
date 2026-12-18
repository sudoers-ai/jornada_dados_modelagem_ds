**Dica 1: onde olhar.** A carga precisa saber até que dia a tabela já está, e a própria
tabela responde: `max(data)`. Tabela vazia é o caso de carregar tudo. Depois, separe a
conta em duas perguntas: quais linhas gravar (só os dias novos) e com que histórico
calcular cada uma delas.
