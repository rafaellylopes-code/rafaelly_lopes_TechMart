/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafaelly Fernanda Henrique Lopes]
   TURMA: [2 médio] | DATA: [D]
   ARQUIVO: [ 03_sprint3_ddl.sql]
   ===================================================================== */
-- SPRINT 03: Automação Operacional, Segurança e Contingência --

USE db_techmart;

-- CAMPANHA PROMOCIONAL
DELIMITER //

DROP PROCEDURE IF EXISTS sp_aplicar_desconto_categoria //

CREATE PROCEDURE sp_aplicar_desconto_categoria (
    IN p_id_categoria INT,
    IN p_percentual DECIMAL(5,2)
)

BEGIN
    DECLARE v_qtd_afetada INT DEFAULT 0;

    -- TEM Q SER MAIOR QUE 0% POREM NAO PODE PASSAR DE 50% 
    IF p_percentual <= 0 OR p_percentual > 50 THEN -- THEN SIGNIFICA UMA ACÃO Q VAI SER EXECUTADA 
        SIGNAL SQLSTATE '45000' -- CANCELA TUDO OQ ACONTECE (MSG DE ERRO) 
        SET MESSAGE_TEXT = 'ERRO DE SEGURANÇA: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    END IF;

    -- ATUALIZA OS PREÇOS 
    UPDATE produtos
    SET preco = preco - (preco * (p_percentual / 100))
    WHERE id_categoria = p_id_categoria;

    -- MOSTRA AS LINHAS Q FOI AFETADA 
    SET v_qtd_afetada = ROW_COUNT(); -- CONTA AS LINHAS 

    -- REGISTRA AS MUDANÇAS 
    INSERT INTO log_auditoria_operacoes (tabela_afetada, operacao, descricao, data_hora)
    VALUES (
        'produtos',
        'UPDATE (PROMOÇÃO)',
        CONCAT('Desconto de ', p_percentual, '% aplicado na categoria ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetada), -- CONCAT JUNTA DOIS OU MAIS TEXTO EM UMA UNICA STRING --
        NOW()
    );
END //

-- CLASSIFICADOR DE CLIENTES 
DROP FUNCTION IF EXISTS fn_classificar_fidelidade_cliente //

CREATE FUNCTION fn_classificar_fidelidade_cliente(p_id_cliente INT)
RETURNS VARCHAR(30)
DETERMINISTIC -- VOLTA OS MESMOS RESULTADOS SE NÃO HOUVER MODIFICAÇÃO NOS VALORES
READS SQL DATA -- AVISA O BANCO Q VAI TER LEITURA DAS TABELAS MAS SEM ACONTECER NENHUMA MODIFICAÇAO

BEGIN
    DECLARE v_total_gasto DECIMAL(10,2) DEFAULT 0.00;
    DECLARE v_selo VARCHAR(30);

    -- SOMA O VALOR DAS COMPRAS
    SELECT COALESCE(SUM(valor_total), 0.00)
    INTO v_total_gasto
    FROM pedidos
    WHERE id_cliente = p_id_cliente;

    -- CLASSIFICA DE CADA CLIENTE EM "CATEGORIAS"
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

-- BARREIRA CONTRA OS FURO NO ESTOQUE
DROP TRIGGER IF EXISTS trg_itens_pedido_before_insert //

CREATE TRIGGER trg_tb_pedidos_before_insert
BEFORE INSERT ON tb_itens_pedido 
FOR EACH ROW -- USADO NA CRIAÇÃO DE UMA TRIGGER PARA EXECUTAR UMA VEZ PARA CADA LINHA AFETADA
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_oficial DECIMAL(10,2);

    -- BUSCA O PREÇO E O ESTOQUE ATUAL 
    SELECT estoque, preco
    INTO v_estoque_atual, v_preco_oficial
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    -- BARREIRA CONTRA O FURO NO ESTOQUE 
    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000' -- USADO PRA FORÇAR UM ERRO DE FORMA PROPOSITAL
        SET MESSAGE_TEXT = 'ESTOQUE INSUFICIENTE: A quantidade solicitada excede o saldo disponível na prateleira.'; -- MENSAGEM Q VAI APARECER COM O ERRO
    END IF;

    -- PRENCHE AUTOMATICAMENTE SE COLOCAR 0 OU NÃO COLOCAR NADA
    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_oficial;
    END IF;
END //

DELIMITER 

--  BAIXA AUTOMATICA NO ESTOQUE 
DROP TRIGGER IF EXISTS trg_itens_pedido_after_insert//

CREATE TRIGGER trg_itens_pedido_after_insert
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    -- DEDUZ UMA QUATIDADE Q FOI VEDIDA DO ESTOQUE 
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    -- SOMA O VALOR NO TOTAL DO PEDIDO
    UPDATE pedidos
    SET valor_total = valor_total + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;
END //

-- VOLTA AUTOMATICAMENTE QUANDO CANCELAR
DROP TRIGGER IF EXISTS trg_itens_pedido_after_delete//

CREATE TRIGGER trg_itens_pedido_after_delete
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    -- QUANDO CANCELA A QUANTIDADE VOLTA PRO ESTOQUE
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    -- TIRA O VALOR DO ITEM Q FOI CONCELADO DO VALOR TOTAL
    UPDATE pedidos
    SET valor_total = valor_total - (OLD.quantidade * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;
END //

DELIMITER ;

-- MASSA DE DADOS E TESTES DE VALIDAÇÃO

-- LIMPA TUDO CASO EU PRECISE RODAR DE NOVO
DROP USER IF EXISTS 'admin_dba'@'localhost';
DROP USER IF EXISTS 'gerente_comercial'@'localhost';
DROP USER IF EXISTS 'operador_pdv'@'localhost';

-- ADMINISTRADOR DO BANCO
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- GERENTE COMERCIAL
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT UPDATE ON db_techmart.tb_produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- OPERADOR DE CAIXA
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.tb_produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.tb_clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.tb_pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.tb_itens_pedido TO 'operador_pdv'@'localhost';

-- REMOVE AS ALTERAÇOES FEITAS PELO GERENTE 
REVOKE UPDATE ON db_techmart.tb_produtos FROM 'gerente_comercial'@'localhost';

-- APLICA AS ALTERAÇOES 
FLUSH PRIVILEGES;

-- TESTES

DROP DATABASE db_techmart;
USE db_techmart;

-- MOSTRA QUE VOLTARAM 

SELECT * FROM tb_produtos;

-- MOSTTA Q A FUNCTION VOLTOU FUNCIONANDO

SELECT fn_classificador_fidelidade_cliente(5000.00) AS teste_fidelidade;

-- MOSTRA Q AS TRIGGER VOLTOU 

SHOW PROCEDURE STATUS WHERE Db = "db_techmart";
SHOW TRIGGERS FROM db_techmart;
