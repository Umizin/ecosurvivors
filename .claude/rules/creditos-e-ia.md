# Regra: origem declarada e trabalho explicável

"O que o grupo não consegue explicar não conta como trabalho do grupo." (slide 9)

## Créditos
- Todo asset (sprite, som, fonte, música) entra em `CREDITOS.md` **antes** de ser usado: nome, autor, link, licença, onde é usado.
- Só licenças compatíveis: CC0, CC-BY (com atribuição) ou criação própria. Sem licença clara = não usar.
- Código de terceiros (snippets, bibliotecas) também entra, com link.

## Uso de IA (inclui estes agents)
- `CREDITOS.md` tem uma seção "Uso de IA generativa" com: ferramenta, para quê, quais arquivos e como o grupo revisou.
- Todo arquivo de código criado ou alterado substancialmente por um agent recebe uma linha no registro `docs/registro-ia.md`: data, agent, arquivo, resumo do que foi feito.
- Imagens geradas por IA: declarar ferramenta e prompt.

## Explicabilidade
- Funções com lógica não óbvia levam um comentário curto do **porquê**, não do quê.
- Evitar abstrações "espertas" que o grupo não usaria. Preferir o código simples e legível.
- Depois de cada marco, rodar a skill `preparar-defesa` para gerar perguntas e respostas sobre o que mudou.
