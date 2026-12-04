/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafaelly Fernanda Henrique Lopes]
   TURMA: [2 médio] | DATA: [D]
   ARQUIVO: [ 01_sprint1_ddl.sql]
   ===================================================================== */
DROP DATABASE IF EXISTS db_techmart;
CREATE DATABASE db_techmart;
USE db_techmart;

CREATE TABLE IF NOT EXISTS tb_regioes (
id_regiao INT PRIMARY KEY auto_increment,
nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS tb_filiais (
id_filial INT PRIMARY KEY,
nome_filial VARCHAR (100) NOT NULL,
cidade VARCHAR (50), 
id_regiao INT,
 FOREIGN KEY (id_regiao) REFERENCES tb_regioes (id_regiao) );
 
 CREATE TABLE IF NOT EXISTS tb_departamentos (
 id_departamento INT PRIMARY KEY,
 nome_departamento VARCHAR (100) NOT NULL );
 

CREATE TABLE IF NOT EXISTS tb_colaboradores (
matricula INT AUTO_INCREMENT PRIMARY KEY,
nome_colaborador VARCHAR (100) NOT NULL,
email_colaborador VARCHAR (50),
cargo VARCHAR (50),
salario DECIMAL(10, 2),
id_filial INT,
id_departamento INT,
id_supervisor INT,
FOREIGN KEY (id_filial) REFERENCES tb_filiais (id_filial),
FOREIGN KEY (id_departamento) REFERENCES tb_departamentos (id_departamento),
FOREIGN KEY AUTO_INCREMENT (id_supervisor)  REFERENCES tb_colaboradores (matricula)
);

CREATE TABLE IF NOT EXISTS tb_clientes (
id_cliente INT PRIMARY KEY,
nome_cliente VARCHAR (100) NOT NULL,
tipo_cliente VARCHAR (20) CHECK (tipo_cliente IN ('PF', 'PJ') ),
cidade VARCHAR (100) );

CREATE TABLE IF NOT EXISTS tb_categorias (
id_categoria INT PRIMARY KEY,
nome_categoria VARCHAR (50) NOT NULL );

CREATE TABLE IF NOT EXISTS tb_produtos (
id_produto INT PRIMARY KEY,
nome_produto VARCHAR (150)NOT NULL UNIQUE,
preco DECIMAL (10,2) NOT NULL,
estoque INT NOT NULL DEFAULT 0,
id_categoria INT NOT NULL,
FOREIGN KEY (id_categoria) REFERENCES tb_categorias (id_categoria)
);

CREATE TABLE IF NOT EXISTS tb_pedidos (
id_pedido INT PRIMARY KEY,
data_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
id_filial INT NOT NULL,
matricula INT NOT NULL, 
id_cliente INT,
valor_total DECIMAL (10,2) NOT NULL DEFAULT 0,
FOREIGN KEY (id_filial) REFERENCES tb_filiais (id_filial),
FOREIGN KEY (matricula) REFERENCES tb_colaboradores (matricula),
FOREIGN KEY (id_cliente) REFERENCES tb_clientes (id_cliente) );




CREATE TABLE IF NOT EXISTS itens_pedidos (
id_item INT AUTO_INCREMENT PRIMARY KEY,
id_pedido INT NOT NULL,
id_produto INT NOT NULL,
quantidade INT NOT NULL,
preco_unitario DECIMAL (10,2) NOT NULL,
FOREIGN KEY (id_pedido) REFERENCES tb_pedidos (id_pedido),
FOREIGN KEY (id_produto) REFERENCES tb_produtos (id_produto) );

CREATE TABLE IF NOT EXISTS tb_log_auditoria_operacoes (
id_log INT AUTO_INCREMENT PRIMARY KEY,
data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
tipo_operacao VARCHAR (50)  NOT NULL,
descricao TEXT NOT NULL,
usuario_banco VARCHAR (100) NOT NULL DEFAULT (CURRENT_USER) );

