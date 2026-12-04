/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafaelly Fernanda Henrique Lopes]
   TURMA: [2 médio] | DATA: [D]
   ARQUIVO: [ 03_sprint3_ddl.sql]
   ===================================================================== */
USE db_techmart;

DELIMITER //

DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria //

CREATE PROCEDURE sp_aplicar_desconto_categoria (
    IN p_id_categoria INT,
    IN p_percentual DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetada INT DEFAULT 0;

    IF p_percentual <= 0 OR p_percentual > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ERRO DE SEGURANÇA: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    UPDATE tb_produtos
    SET preco = preco - (preco * (p_percentual / 100))
    WHERE id_categoria = p_id_categoria;

    SET v_qtd_afetada = ROW_COUNT();

    INSERT INTO log_auditoria_operacoes (tabela_afetada, operacao, descricao, data_hora)
    VALUES (
        'tb_produtos',
        'UPDATE (PROMOÇÃO)',
        CONCAT('Desconto de ', p_percentual, '% aplicado na categoria ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetada),
        NOW()
    );
END //

DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente //

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_selo VARCHAR(30);

    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM tb_pedidos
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

DROP TRIGGER IF EXISTS trg_itens_pedido_before_insert //

CREATE TRIGGER trg_itens_pedido_before_insert
BEFORE INSERT ON tb_itens_pedido 
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    SELECT estoque, preco
    INTO v_estoque_atual, v_preco_oficial
    FROM tb_produtos
    WHERE id_produto = NEW.id_produto;

    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'ESTOQUE INSUFICIENTE: A quantidade solicitada excede o saldo disponível na prateleira.';
    END IF;

    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //

DROP TRIGGER IF EXISTS trg_itens_pedido_after_insert //

CREATE TRIGGER trg_itens_pedido_after_insert
AFTER INSERT ON tb_itens_pedido
FOR EACH ROW
BEGIN
    UPDATE tb_produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    UPDATE tb_pedidos
    SET valor_total = valor_total + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;
END //

DROP TRIGGER IF EXISTS trg_itens_pedido_after_delete //

CREATE TRIGGER trg_itens_pedido_after_delete
AFTER DELETE ON tb_itens_pedido
FOR EACH ROW
BEGIN
    UPDATE tb_produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    UPDATE tb_pedidos
    SET valor_total = valor_total - (OLD.quantidade * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;
END //

DELIMITER ;

DROP USER IF EXISTS 'admin_dba'@'localhost';
DROP USER IF EXISTS 'gerente_comercial'@'localhost';
DROP USER IF EXISTS 'operador_pdv'@'localhost';

CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON db_techmart.tb_produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.tb_produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.tb_clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.tb_pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.tb_itens_pedido TO 'operador_pdv'@'localhost';

REVOKE UPDATE ON db_techmart.tb_produtos FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;

SELECT * FROM tb_produtos;

SELECT fn_classificar_fidelidade_cliente(1) AS teste_fidelidade;

SHOW PROCEDURE STATUS WHERE Db = 'db_techmart';
SHOW TRIGGERS FROM db_techmart;