/* =====================================================================
   HOMOLOGAÇÃO TÉCNICA: TECHMART CORPORATE SYSTEMS (db_techmart)
   CANDIDATO(A): [Rafaelly Fernanda Henrique Lopes]
   TURMA: [2 médio] | DATA: [D]
   ARQUIVO: [ 01_sprint1_ddl.sql]
   ===================================================================== */

DROP DATABASE IF EXISTS db_techmart; -- APAGA TUDO POR CONTA DO MEU ERRO 
CREATE DATABASE IF NOT EXISTS db_techmart;
USE db_techmart;

-- CRIANDO AS TABELAS -- 

-- 1:Atuação Geográfica (regioes e filiais) --

CREATE TABLE tb_regiao (
    id_regiao INT AUTO_INCREMENT PRIMARY KEY,
    nome_regiao VARCHAR(50) NOT NULL
);

CREATE TABLE tb_filial (
    id_filial INT AUTO_INCREMENT PRIMARY KEY,
    nome_fllial VARCHAR(100),
    cidade VARCHAR(100),
    id_regiao INT,
    FOREIGN KEY (id_regiao) REFERENCES tb_regiao(id_regiao)
);

-- 2:Estrutura de Pessoas e Liderança (departamentos e colaboradores) --

CREATE TABLE tb_departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nome_departamento VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE tb_colaboradores (
    id_colaborador INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email_corporativo VARCHAR(150) NOT NULL UNIQUE,
    cargo VARCHAR(50),
    salario DECIMAL(10, 2) CHECK (salario > 0),
    id_supervisor INT,
    id_filial INT,
    id_departamento INT,
	FOREIGN KEY (id_supervisor) REFERENCES tb_colaboradores(id_colaborador),
    FOREIGN KEY (id_filial) REFERENCES tb_filial(id_filial),
    FOREIGN KEY (id_departamento) REFERENCES tb_departamentos(id_departamento)
);

-- 3:Carteira de Clientes (clientes) --

CREATE TABLE tb_clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome_cliente VARCHAR(100) NOT NULL,
    documento_cliente VARCHAR(11) NOT NULL,
	tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    cidade VARCHAR(100)
);

-- 4:Catálogo de Mercadorias (categorias e produtos) --

CREATE TABLE tb_categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(50) NOT NULL
);

CREATE TABLE tb_produtos (
    id_produtos INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(100) NOT NULL,
    preco DECIMAL (10, 2) CHECK (preco >= 0),
    estoque INT NOT NULL CHECK (estoque > 0),
    id_categoria INT,
    FOREIGN KEY (id_categoria) REFERENCES tb_categoria(id_categoria)
);

-- 5:Operação de Vendas (pedidos e itens_pedido) --

CREATE TABLE tb_pedidos (
    id_pedidos INT AUTO_INCREMENT PRIMARY KEY,
    data_pedidos DATE,
    id_colaborador INT,
    id_cliente INT,
    id_filial INT,
    valor_total DECIMAL (10, 2),
    FOREIGN KEY (id_cliente) REFERENCES tb_clientes(id_cliente),
    FOREIGN KEY (id_filial) REFERENCES tb_filial(id_filial),
    FOREIGN KEY (id_colaborador) REFERENCES tb_colaboradores(id_colaborador)
);


CREATE TABLE tb_itens_pedido (
    id_item_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES tb_pedidos(id_pedidos),
    FOREIGN KEY (id_produto) REFERENCES tb_produtos(id_produtos)
);
-- 6:Rastreabilidade do Sistema (log_auditoria_operacoes) --

CREATE TABLE tb_log_auditoria_operacoes (
    id_log BIGINT AUTO_INCREMENT PRIMARY KEY,
    data_hora_ocorrencia DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(30) NOT NULL, 
    descricao_evento TEXT NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);