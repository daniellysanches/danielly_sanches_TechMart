USE tb_vendas;

CREATE TABLE IF NOT EXISTS categorias (
id_categoria INT PRIMARY KEY AUTO_INCREMENT,
nome_categoria VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO categorias (id_categoria, nome_categoria) VALUES
(1, 'Eletronicos'),
(2, 'Vestuario'),
(3, 'Livros'),
(4, 'Diversos');

CREATE TABLE IF NOT EXISTS produtos (
id_produto INT PRIMARY KEY AUTO_INCREMENT,
nome_produto VARCHAR(100) NOT NULL,
preco_unitario DECIMAL(10, 2) NOT NULL,
estoque INT DEFAULT 0,
id_categoria INT,
FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
);

drop table produtos;

INSERT INTO produtos (id_produto, nome_produto, preco_unitario, estoque, id_categoria) VALUES
(1001, 'Notebook Gamer', 4500.00, 15, 1),
(1002, 'Mouse Sem fio', 120.00, 50, 1),
(1003, 'Monitor 27 pol', 1400.00, 20, 1),
(1004, 'jaqueta de Couro', 350.00, 8, 2),
(1005, 'Camisa Social', 200.00, 30, 2),
(1006, 'Livro SQL Avançado', 150.00, 100, 3);

CREATE TABLE IF NOT EXISTS log_reajustes (
id_log INT PRIMARY KEY AUTO_INCREMENT,
data_reajuste DATETIME DEFAULT CURRENT_TIMESTAMP,
id_categoria INT,
percentual_aplicado DECIMAL(5,2),
total_produtos_afetados INT,
usuario VARCHAR(50) DEFAULT 'SISTEMA_AUTO'
);

DELIMITER //

CREATE PROCEDURE sp_exemplo()
BEGIN

SELECT 'Ola Mundo';
END //

DELIMITER ;

CALL sp_exemplo()


DELIMITER //

CREATE FUNCTION fn_calcular_desconto(p_valor DECIMAL(10, 2), p_porcentagem DECIMAL(5,2))
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE v_resultado DECIMAL(10, 2);
    SET v_resultado = p_valor - (p_valor * (p_porcentagem / 100));
    RETURN v_resultado;
END //

DELIMITER //

DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categori(
IN p_id_categoria INT,
IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN

DECLARE v_quantidade_afetada INT DEFAULT 0;

UPDATE produtos
SET preco_unitario = preco_unitario - (preco_unitario * (p_percentual_desconto / 100))
WHERE id_categoria = p_id_categoria;

SET v_quantidade_afetada = ROW_COUNT();

INSERT INTO log_reajustes (id_categoria, percentual_aplicado, total_produtos_afetados, usuario)
VALUES (p_id_categoria, p_percentual_desconto, v_quantidade_afetada, CURRENT_USER());

SELECT CONCAT('Sucesso! Desconto de' , p_percentual_desconto, '% aplicado em' , v_quantidade_afetada, 'produto(s).') AS Mensagem;

END //

DELIMITER ;

select * from produtos;

SELECT id_produto, nome_produto, preco_unitario FROM produtos WHERE id_categoria = 1;

CALL sp_aplicar_desconto_categoria(1, 10.00);

SELECT id_produto, nome_produto, preco_unitario FROM produtos WHERE id_categoria = 1;

SELECT * FROM log_reajustes;

DELIMITER //

CREATE PROCEDURE sp_registrar_pedido_express (
IN p_id_cliente INT,
IN p_categoria VARCHAR(50),
IN p_valor DECIMAL(10,2),
OUT p_novo_id_pedido INT 
)
BEGIN 

   SELECT COALESCE(MAX(id_pedido), 5000) + 1 INTO p_novo_id_pedido FROM pedidos;
   
   INSERT INTO pedidos (id_pedido, id_cliente, categoria, valor, data_pedido)
   VALUES (p_novo_id_pedido, p_id_cliente, p_categoria, p_valor, CURDATE());
   END//
   
   DELIMITER //
   
   
CALL sp_registrar_pedido_express(101, 'Eletronicos' , 599.00 , @v_id_gerado);

SELECT @v_id_gerado AS ID_do_Pedido_Criado;
SELECT * FROM pedidos WHERE id_pedido = @v_id_gerado;
   

DELIMITER //

CREATE FUNCTION fn_calcular_icms_venda(p_valor_venda DECIMAL(10,2))
RETURNS DECIMAL(10, 2)
DETERMINISTIC
BEGIN
    DECLARE v_imposto DECIMAL(10, 2);
    
IF p_valor_venda <= 500.00 THEN
  SET v_imposto = p_valor_venda * 0.05;
ELSEIF p_valor_venda <= 2000.00 THEN
  SET v_imposto = p_valor_venda * 0.10;
ELSE 
  SET v_imposto = p_valor_venda * 0.15;
  END IF;
  
  RETURN v_imposto;
  END //
  
  DELIMITER //
  
SELECT 
    id_pedido,
    categoria,
    valor,
    fn_calcular_icms_venda(valor) AS imposto_icms_calculated,
    (valor - fn_calcular_icms_venda(valor)) AS valor_liquido
FROM pedidos;


DELIMITER //

CREATE FUNCTION fn_classificar_categoria_cliente(p_id_cliente INT)
RETURNS VARCHAR(20)
READS SQL DATA          
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_categoria VARCHAR(20);

 
    SELECT COALESCE(SUM(valor), 0.00) INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    
    IF v_total_gasto > 2000.00 THEN
        SET v_categoria = 'VIP OURO';
    ELSEIF v_total_gasto >= 5000.00 THEN
        SET v_categoria = 'VIP PRATA';
    ELSE
        SET v_categoria = 'BRONZE';
    END IF;

    RETURN v_categoria;
END //

DELIMITER ;

SELECT
id_cliente,
nome_cliente,
cidade,
fn_classificar_categoria_cliente(id_cliente) AS nivel_fidelidade
FROM clientes;

DELIMITER //

CREATE PROCEDURE sp_listar_produtos_por_categoria(IN p_id_categoria INT)
BEGIN
    SELECT nome_produto, preco_unitario, estoque 
    FROM produtos 
    WHERE id_categoria = p_id_categoria;
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_formatar_moeda(p_valor DECIMAL(10,2)) 
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE v_formatado VARCHAR(50);
    
    SET v_formatado = REPLACE(REPLACE(REPLACE(FORMAT(p_valor, 2), '.', '|'), ',', '.'), '|', ',');
    RETURN CONCAT('R$ ', v_formatado);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_adicionar_estoque(IN p_id_produto INT, IN p_quantidade_adicionada INT)
BEGIN
    DECLARE v_novo_saldo INT;

   
    UPDATE produtos 
    SET estoque = estoque + p_quantidade_adicionada 
    WHERE id_produto = p_id_produto;

  
    SELECT estoque INTO v_novo_saldo FROM produtos WHERE id_produto = p_id_produto;

   
    SELECT CONCAT('Estoque atualizado com sucesso! Novo saldo do produto ', p_id_produto, ': ', v_novo_saldo) AS Mensagem;
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_total_pedidos_cliente(p_id_cliente INT) 
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);
    
    SELECT COALESCE(SUM(valor_total), 0) INTO v_total 
    FROM pedidos 
    WHERE id_cliente = p_id_cliente;
    
    RETURN v_total;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_obter_estatisticas_categoria(
    IN p_id_categoria INT, 
    OUT p_quantidade_total INT, 
    OUT p_preco_medio DECIMAL(10,2)
)
BEGIN
    SELECT COUNT(*), COALESCE(AVG(preco_unitario), 0)
    INTO p_quantidade_total, p_preco_medio
    FROM produtos
    WHERE id_categoria = p_id_categoria;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_reajustar_salario_funcionario(IN p_id_funcionario INT, IN p_percentual DECIMAL(5,2))
BEGIN
    DECLARE v_cargo VARCHAR(50);
    DECLARE v_fator DECIMAL(5,4);

    
    SELECT cargo INTO v_cargo FROM funcionarios WHERE id_funcionario = p_id_funcionario;

    
    IF v_cargo = 'Vendedor' THEN
        SET v_fator = 1 + (p_percentual / 100);
    ELSEIF v_cargo = 'Gerente' THEN
        SET v_fator = 1 + ((p_percentual / 2) / 100);
    ELSE
        SET v_fator = 1.0;
    END IF;

    
    UPDATE funcionarios 
    SET salario = salario * v_fator 
    WHERE id_funcionario = p_id_funcionario;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_excluir_cliente_seguro(IN p_id_cliente INT)
BEGIN
    DECLARE v_qtd_pedidos INT;

    
    SELECT COUNT(*) INTO v_qtd_pedidos FROM pedidos WHERE id_cliente = p_id_cliente;

    
    IF v_qtd_pedidos > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Erro: Não é possível excluir o cliente pois ele possui pedidos registrados.';
    ELSE
        DELETE FROM clientes WHERE id_cliente = p_id_cliente;
        SELECT 'Cliente excluído com sucesso!' AS Mensagem;
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_reajustar_precos_inflacao(IN p_percentual_reajuste DECIMAL(5,2))
BEGIN
    DECLARE v_linhas_afetadas INT;

    
    UPDATE produtos 
    SET preco_unitario = preco_unitario * (1 + (p_percentual_reajuste / 100))
    WHERE estoque < 20;

   
    SET v_linhas_afetadas = ROW_COUNT();

   
    INSERT INTO log_reajustes (data_reajuste, quantidade_alterada, percentual_aplicado)
    VALUES (NOW(), v_linhas_afetadas, p_percentual_reajuste);
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_media_salarial_departamento(p_id_departamento INT) 
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_media DECIMAL(10,2);
    
    SELECT COALESCE(AVG(salario), 0) INTO v_media 
    FROM funcionarios 
    WHERE id_departamento = p_id_departamento;
    
    RETURN v_media;
END //

DELIMITER ;

SELECT id_departamento, SUM(salario) AS folha_salarial
FROM funcionarios
GROUP BY id_departamento
HAVING folha_salarial > (2 * fn_media_salarial_departamento(1)); 




