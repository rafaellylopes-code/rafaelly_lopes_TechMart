
/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafaelly Fernanda Henrique Lopes]
   TURMA: [2 médio] | DATA: [D]
   ARQUIVO: [ 02_sprint2_ddl.sql]
   ===================================================================== */USE db_techmart;

USE db_techmart;
SHOW TABLES;
-- SPRINT 02: Implantação de Dados e Inteligência de Negócio --
 
-- 1. Regiões de Atuação

USE db_techmart;

INSERT INTO tb_regiao(id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

-- 2. Unidades Filiais

INSERT INTO tb_filial (id_filial, nome_fllial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

-- 3. Departamentos Internos

INSERT INTO tb_departamentos (id_departamento, nome_departamento) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

-- 4. Quadro de Colaboradores (Inseridos na ordem da hierarquia para evitar erro de FK)

INSERT INTO tb_colaboradores (id_colaborador, nome, email_corporativo, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

-- 5. Carteira de Clientes

ALTER TABLE tb_clientes MODIFY documento_cliente VARCHAR(20); -- coloquei isso pois tinha colocado uma quantidade menor de esppaço doq o documento iria usar 

INSERT INTO tb_clientes (id_cliente, nome_cliente, documento_cliente, tipo_pessoa, cidade) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

-- 6. Categorias

INSERT INTO tb_categoria (id_categoria, nome_categoria) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

-- 7. Catálogo de Produtos

INSERT INTO tb_produtos (id_produtos, nome_produto, preco, estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

-- 8. Histórico de Pedidos

INSERT INTO tb_pedidos (id_pedidos, data_pedidos, id_cliente, id_filial, id_colaborador, valor_total) VALUES
(5001, '2026-10-01', 101, 10, 4, 13000.00),
(5002, '2026-10-03', 102, 10, 4, 600.00),
(5003, '2026-10-05', 103, 20, 6, 3000.00),
(5004, '2026-10-10', 104, 30, 7, 1600.00),
(5005, '2026-10-12', 101, 10, 4, 1500.00),
(5006, '2026-10-15', NULL, 20, 6, 400.00);

-- 9. Itens dos Pedidos

INSERT INTO tb_itens_pedido (id_item_pedido, id_pedido, id_produto, quantidade, preco_unitario) VALUES
(5001, 5001, 1001, 2, 6000.00),
(5002, 5002, 1002, 2, 500.00),
(5003, 5003, 1003, 1, 200.00),
(5004, 5004, 1004, 1, 400.00),
(5005, 5005, 1005, 2, 1500.00),
(5006, 5006, 1006, 2, 800.00);

-- Parte 2.2: As 10 Demandas de Relatórios da Diretoria (SELECT) --

-- 1. Desempenho das Lojas --

SELECT 
    f.nome_fllial AS tb_filial,
    COUNT(p.id_pedidos) AS valor_total,
    COALESCE(SUM(p.valor_total), 0) AS faturamento_total,
    COALESCE(ROUND(AVG(p.valor_total), 2), 0) AS ticket_medio
FROM tb_filial f
LEFT JOIN tb_pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_fllial
ORDER BY faturamento_total DESC;

-- 2. Capital Parado em Estoque --
SELECT 
    c.nome_categoria AS categoria,
    COUNT(pr.id_produtos) AS qtd_produtos_diferentes,
    SUM(pr.preco * pr.estoque) AS valor_total_estoque
FROM tb_categoria c
INNER JOIN tb_produtos pr ON c.id_categoria = pr.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING SUM(pr.preco * pr.estoque) > 25000.00;

-- 3. Auditoria de Vendas Identificadas --
SELECT 
    p.id_pedidos AS numero_pedido,
    p.data_pedidos AS data_pedido,
    cl.nome_cliente AS cliente,
    cl.tipo_pessoa,
    f.nome_fllial AS filial,
    co.nome AS vendedor,
    p.valor_total
FROM tb_pedidos p
INNER JOIN tb_clientes cl ON p.id_cliente = cl.id_cliente
INNER JOIN tb_filial f ON p.id_filial = f.id_filial
INNER JOIN tb_colaboradores co ON p.id_colaborador = co.id_colaborador
ORDER BY p.data_pedidos;

-- 4. Custo de Pessoal por Área --
SELECT 
    d.nome_departamento AS departamento,
    COUNT(c.id_colaborador) AS total_funcionarios,
    COALESCE(SUM(c.salario), 0) AS custo_folha_salarial
FROM tb_departamentos d
LEFT JOIN tb_colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento
ORDER BY custo_folha_salarial DESC;

-- 5. Revisão do Catálogo de Categorias (com RIGHT JOIN) --
SELECT 
    c.nome_categoria AS categoria,
    p.nome_produto AS produto,
    p.preco
FROM tb_produtos p
RIGHT JOIN tb_categoria c ON p.id_categoria = c.id_categoria
ORDER BY c.id_categoria, p.nome_produto;

-- 6. Mapa de Liderança (Self-Join) --
SELECT 
    sub.nome AS colaborador,
    sub.cargo AS cargo_colaborador,
    sub.salario,
    sup.nome AS supervisor,
    sup.cargo AS cargo_supervisor
FROM tb_colaboradores sub
LEFT JOIN tb_colaboradores sup ON sub.id_supervisor = sup.id_colaborador
ORDER BY sub.id_colaborador;

-- 7. Salários Acima do Padrão da Empresa (Subquery Escalar) --
SELECT 
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    f.nome_fllial AS filial
FROM tb_colaboradores c
INNER JOIN tb_filial f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM tb_colaboradores)
ORDER BY c.salario DESC;

-- 8. Campanha de Marketing — Clientes Ativos vs. Inativos (EXISTS / NOT EXISTS) --

-- Relatório 8a (Fidelização - Já compraram) --
SELECT 
    c.id_cliente,
    c.nome_cliente AS nome,
    c.cidade
FROM tb_clientes c
WHERE EXISTS (
    SELECT 1 
    FROM tb_pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

-- Relatório 8b (Reativação - Nunca compraram) --
SELECT 
    c.id_cliente,
    c.nome_cliente AS nome,
    c.cidade
FROM tb_clientes c
WHERE NOT EXISTS (
    SELECT 1 
    FROM tb_pedidos p 
    WHERE p.id_cliente = c.id_cliente
);


-- 9. Mapeamento Geográfico Unificado (UNION ALL) --
SELECT 
    nome_cliente AS nome, 
    cidade, 
    'Cliente' AS origem
FROM tb_clientes
UNION ALL
SELECT 
    nome_fllial AS nome, 
    cidade, 
    'Filial' AS origem
FROM tb_filial
ORDER BY cidade, origem;


-- 10. Premiação de Vendedores Destaque (CTE / Tabela Temporária) --
WITH VendasPorVendedor AS (
    SELECT 
        c.id_colaborador,
        c.nome AS vendedor,
        SUM(p.valor_total) AS total_vendido
    FROM tb_colaboradores c
    INNER JOIN tb_pedidos p ON c.id_colaborador = p.id_colaborador
    GROUP BY c.id_colaborador, c.nome
)
SELECT 
    vendedor,
    total_vendido
FROM VendasPorVendedor
WHERE total_vendido > (SELECT AVG(total_vendido) FROM VendasPorVendedor)
ORDER BY total_vendido DESC;
