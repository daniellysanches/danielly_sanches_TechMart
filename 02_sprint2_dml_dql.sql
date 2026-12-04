USE db_techmart;

INSERT INTO regioes (id_regiao, nome_regiao) VALUES
(1, 'Sudeste'),
(2, 'Sul'),
(3, 'Nordeste');

INSERT INTO filiais (id_filial, nome_filial, cidade, id_regiao) VALUES
(10, 'TechMart SP Paulista', 'São Paulo', 1),
(20, 'TechMart RJ Copacabana', 'Rio de Janeiro', 1),
(30, 'TechMart PR Curitiba', 'Curitiba', 2),
(40, 'TechMart PE Recife', 'Recife', 3);

INSERT INTO departamentos (id_departamento, nome_departamento) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

INSERT INTO colaboradores (id_colaborador, nome_colaborador, email_corporativo, cargo, salario, id_filial, id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor Geral', 12000.00, 10, 2, NULL),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Líder de TI', 8500.00, 10, 1, 1),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5800.00, 10, 1, 2),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4200.00, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9000.00, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3400.00, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analista de RH', 4600.00, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2100.00, 40, NULL, 3);

INSERT INTO clientes (id_cliente, nome_cliente, documento, tipo_pessoa, cidade) VALUES
(101, 'Alpha Tech Solutions SA', '11.222.333/0001-01', 'PJ', 'São Paulo'),
(102, 'Ana Beatriz Nogueira', '123.456.789-00', 'PF', 'São Paulo'),
(103, 'Carlos Eduardo Lopes', '234.567.890-11', 'PF', 'Rio de Janeiro'),
(104, 'SulVarejo Comércio LTDA', '44.555.666/0001-99', 'PJ', 'Curitiba'),
(105, 'Fernanda Vasconcelos', '345.678.901-22', 'PF', 'Belo Horizonte'),
(106, 'Nordeste Digital ME', '77.888.999/0001-55', 'PJ', 'Recife');

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, estoque_atual, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00, 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00, 60, 2),
(1004, 'Teclado Mecânico RGB', 400.00, 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00, 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

INSERT INTO pedidos (id_pedido, data_pedido, valor_total, id_filial, id_colaborador, id_cliente) VALUES
(5001, '2026-10-01 10:00:00', 13000.00, 10, 4, 101),
(5002, '2026-10-03 14:30:00', 600.00, 10, 4, 102),
(5003, '2026-10-05 11:15:00', 3000.00, 20, 6, 103),
(5004, '2026-10-10 16:45:00', 1600.00, 30, 7, 104),
(5005, '2026-10-12 09:20:00', 1500.00, 10, 4, 101),
(5006, '2026-10-15 17:10:00', 400.00, 20, 6, NULL);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario_praticado) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);

SELECT 
    f.nome_filial AS Filial,
    COUNT(p.id_pedido) AS Total_Pedidos,
    COALESCE(SUM(p.valor_total), 0.00) AS Faturamento_Total,
    COALESCE(ROUND(AVG(p.valor_total), 2), 0.00) AS Ticket_Medio
FROM filiais f
LEFT JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_filial
ORDER BY Faturamento_Total DESC;

SELECT 
    c.nome_categoria AS Categoria,
    SUM(p.preco_unitario * p.estoque_atual) AS Capital_Em_Estoque
FROM categorias c
INNER JOIN produtos p ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nome_categoria
HAVING SUM(p.preco_unitario * p.estoque_atual) > 25000.00;

SELECT 
    p.id_pedido AS Numero_Pedido,
    p.data_pedido AS Data_Compra,
    cl.nome_cliente AS Cliente,
    cl.tipo_pessoa AS Tipo_Pessoa,
    f.nome_filial AS Filial,
    co.nome_colaborador AS Vendedor,
    p.valor_total AS Valor_Total
FROM pedidos p
INNER JOIN clientes cl ON p.id_cliente = cl.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores co ON p.id_colaborador = co.id_colaborador
ORDER BY p.id_pedido;

SELECT 
    d.nome_departamento AS Departamento,
    COUNT(c.id_colaborador) AS Qtd_Funcionarios,
    COALESCE(SUM(c.salario), 0.00) AS Custo_Folha_Salarial
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamento = c.id_departamento
GROUP BY d.id_departamento, d.nome_departamento;

SELECT 
    c.nome_categoria AS Categoria,
    p.nome_produto AS Produto,
    p.preco_unitario AS Preco_Unitario
FROM produtos p
RIGHT JOIN categorias c ON p.id_categoria = c.id_categoria
ORDER BY c.id_categoria, p.nome_produto;

SELECT 
    sub.nome_colaborador AS Colaborador,
    sub.cargo AS Cargo_Colaborador,
    sub.salario AS Salario,
    COALESCE(sup.nome_colaborador, 'Sem Supervisor (Topo)') AS Supervisor,
    COALESCE(sup.cargo, '-') AS Cargo_Supervisor
FROM colaboradores sub
LEFT JOIN colaboradores sup ON sub.id_supervisor = sup.id_colaborador
ORDER BY sub.id_colaborador;

SELECT 
    c.nome_colaborador AS Colaborador,
    c.cargo AS Cargo,
    c.salario AS Salario,
    f.nome_filial AS Filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM colaboradores)
ORDER BY c.salario DESC;

SELECT 
    c.id_cliente AS Codigo,
    c.nome_cliente AS Nome,
    c.cidade AS Cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

SELECT 
    c.id_cliente AS Codigo,
    c.nome_cliente AS Nome,
    c.cidade AS Cidade
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1 
    FROM pedidos p 
    WHERE p.id_cliente = c.id_cliente
);

SELECT 
    nome_cliente AS Nome,
    cidade AS Cidade,
    'Cliente' AS Tipo_Registro
FROM clientes
UNION ALL
SELECT 
    nome_filial AS Nome,
    cidade AS Cidade,
    'Filial' AS Tipo_Registro
FROM filiais;

WITH Vendas_Por_Colaborador AS (
    SELECT 
        c.id_colaborador,
        c.nome_colaborador,
        SUM(p.valor_total) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.id_colaborador = p.id_colaborador
    GROUP BY c.id_colaborador, c.nome_colaborador
)

SELECT 
    id_colaborador AS Matricula,
    nome_colaborador AS Vendedor,
    total_vendido AS Volume_Total_Vendido
FROM Vendas_Por_Colaborador
WHERE total_vendido > (SELECT AVG(total_vendido) FROM Vendas_Por_Colaborador)
ORDER BY total_vendido DESC;