USE tb_vendas;


CREATE TABLE IF NOT EXISTS log_auditoria_operacoes (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    data_operacao DATETIME DEFAULT CURRENT_TIMESTAMP,
    rotina VARCHAR(100),
    descricao VARCHAR(255),
    registros_afetados INT,
    usuario VARCHAR(50)
);


DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categori;
DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria;


DELIMITER //

CREATE PROCEDURE sp_aplicar_desconto_categoria (
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_quantidade_afetada INT DEFAULT 0;


    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    ELSE
        
        UPDATE produtos
     
        SET v_quantidade_afetada = ROW_COUNT();


        INSERT INTO log_auditoria_operacoes (
            rotina,
            descricao,
            registros_afetados,
            usuario
        ) VALUES (
            'sp_aplicar_desconto_categoria',
            CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ID ', p_id_categoria),
            v_quantidade_afetada,
            CURRENT_USER()
        );

        SELECT CONCAT('Sucesso! Desconto de ', p_percentual_desconto, '% aplicado em ', v_quantidade_afetada, ' produto(s).') AS Mensagem;
    END IF;
END //

DELIMITER ;


CALL sp_aplicar_desconto_categoria(1, 60.00);


CALL sp_aplicar_desconto_categoria(1, 0);


CALL sp_aplicar_desconto_categoria(1, 10.00);

SELECT * FROM produtos WHERE id_categoria = 1;
SELECT * FROM log_auditoria_operacoes;


USE tb_vendas;

DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente;

DELIMITER //

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT) 
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_selo VARCHAR(30);

    
    SELECT COALESCE(SUM(valor), 0.00) INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

  
    IF v_total_gasto > 10000.00 THEN
        SET v_selo = 'DIAMANTE';
    ELSEIF v_total_gasto >= 2000.00 THEN
        SET v_selo = 'OURO';
    ELSEIF v_total_gasto >= 1.00 THEN
        SET v_selo = 'PRATA';
    ELSE
        SET v_selo = 'PROSPECT (SEM COMPRAS)';
    END IF;

    RETURN v_selo;
END //

DELIMITER ;

SELECT 

    id_cliente, 
    nome_cliente, 
    fn_classificar_fidelidade_cliente(id_cliente) AS selo_fidelidade
FROM clientes;

USE tb_vendas;

DROP TRIGGER IF EXISTS trg_devolucao_item_pedido;

DELIMITER //

CREATE TRIGGER trg_devolucao_item_pedido
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_valor_estornado DECIMAL(10, 2);

    
    SET v_valor_estornado = OLD.quantidade * OLD.preco_unitario;

    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

   
    UPDATE pedidos
    SET valor_total = GREATEST(0, valor_total - v_valor_estornado)
    WHERE id_pedido = OLD.id_pedido;

   
    INSERT INTO log_auditoria_operacoes (
        rotina,
        descricao,
        registros_afetados,
        usuario
    ) VALUES (
        'trg_devolucao_item_pedido (DELETE)',
        CONCAT('Estorno do produto ID ', OLD.id_produto, ' (Qtd: ', OLD.quantidade, ') removido do pedido ID ', OLD.id_pedido, '. Valor abatido: R$ ', v_valor_estornado),
        1,
        CURRENT_USER()
    );
END //

DELIMITER ;


DROP USER IF EXISTS 'admin_dba'@'localhost';


CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';


GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

FLUSH PRIVILEGES;

SHOW GRANTS FOR 'admin_dba'@'localhost';


DROP USER IF EXISTS 'admin_dba'@'localhost';
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';


GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;


DROP USER IF EXISTS 'admin_dba'@'localhost';
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON tb_vendas.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

DROP USER IF EXISTS 'gerente_comercial'@'localhost';
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON tb_vendas.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON tb_vendas.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE tb_vendas.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION tb_vendas.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

DROP USER IF EXISTS 'operador_pdv'@'localhost';
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON tb_vendas.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON tb_vendas.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON tb_vendas.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON tb_vendas.itens_pedido TO 'operador_pdv'@'localhost';

FLUSH PRIVILEGES;


REVOKE UPDATE ON tb_vendas.produtos FROM 'gerente_comercial'@'localhost';


FLUSH PRIVILEGES;


SHOW GRANTS FOR 'gerente_comercial'@'localhost';

