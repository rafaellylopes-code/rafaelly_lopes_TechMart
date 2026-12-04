DROP USER IF EXISTS 'admin_dba'@'localhost';
DROP USER IF EXISTS 'gerente_comercial'@'localhost';
DROP USER IF EXISTS 'operador_pdv'@'localhost';

CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE, DELETE ON db_techmart.tb_produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@2026';
GRANT SELECT ON db_techmart.tb_produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.tb_clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.tb_pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedidos TO 'operador_pdv'@'localhost';

REVOKE INSERT, UPDATE, DELETE ON db_techmart.tb_produtos FROM 'gerente_comercial'@'localhost';

FLUSH PRIVILEGES;
