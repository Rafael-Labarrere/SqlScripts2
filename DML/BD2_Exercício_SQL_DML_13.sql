/*
BD2 - 2o Bim -Atividade de SQL - Exercícios de DML - Select - Queries dificuldade média
alta - 1
Queries implementadas na linguagem SQL aplicadas no SGBDR Oracle, apoiadas no
SqlDeveloper. Utilizar o MER Físico e BD Pedido disponibilizado para treinamento da disciplina
de Banco de Dados.
Selecionar dados em tabelas do projeto PEDIDO, em conformidade com os enunciados a
seguir:
*/

-- a. Obter o produto(CODIGO e DESCRICAO) mais pedidos nos últimos 2 anos
-- com pedidos realizados. Ordenado crescente pela descrição.
-- RESOLUÇÃO:

SELECT PRODUTO.CODIGO, PRODUTO.DESCRICAO, COUNT(ITEM_PRODUTO.NUMERO_PED)
FROM PRODUTO
INNER JOIN ITEM_PRODUTO ON PRODUTO.CODIGO = ITEM_PRODUTO.CODIGO_PRO
INNER JOIN PEDIDO ON ITEM_PRODUTO.NUMERO_PED = PEDIDO.NUMERO
GROUP BY PRODUTO.CODIGO, PRODUTO.DESCRICAO 
ORDER BY PRODUTO.DESCRICAO;

-- b. Listar a maior diferença entre os preços unitários dos produtos
-- pedidos.
-- RESOLUÇÃO:

SELECT  ( MAX(PRECO_UNITARIO) - MIN(PRECO_UNITARIO) ) AS DIFERENCA
FROM ITEM_PRODUTO;


-- c. Listar os produtos ainda não pedidos. Mostrar: Produto (CODIGO e
-- DESCRICAO), ordenados pela descrição de produtos decrescente.
-- RESOLUÇÃO:


SELECT PRODUTO.CODIGO, PRODUTO.DESCRICAO
FROM PRODUTO
LEFT JOIN ITEM_PRODUTO ON PRODUTO.CODIGO = ITEM_PRODUTO.CODIGO_PRO
WHERE ITEM_PRODUTO.CODIGO_PRO IS NULL;