

CREATE DATABASE IF NOT EXISTS db_techmart
DEFAULT CHARACTER SET utf8mb4
DEFAULT COLLATE utf8mb4_unicode_ci;

USE db_techmart;



CREATE TABLE IF NOT EXISTS regioes (
    id_regiao INT PRIMARY KEY AUTO_INCREMENT,
    nome_regiao VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS filiais (
    id_filial INT PRIMARY KEY AUTO_INCREMENT,
    nome_filial VARCHAR(100) NOT NULL UNIQUE,
    cidade VARCHAR(80) NOT NULL,
    id_regiao INT NOT NULL,
    CONSTRAINT fk_filiais_regioes 
        FOREIGN KEY (id_regiao) REFERENCES regioes (id_regiao)
);



CREATE TABLE IF NOT EXISTS departamentos (
    id_departamento INT PRIMARY KEY AUTO_INCREMENT,
    nome_departamento VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS colaboradores (
    id_colaborador INT PRIMARY KEY AUTO_INCREMENT,
    nome_colaborador VARCHAR(100) NOT NULL,
    email_corporativo VARCHAR(120) NOT NULL UNIQUE,
    cargo VARCHAR(60) NOT NULL,
    salario DECIMAL(10, 2) NOT NULL,
    id_filial INT NOT NULL,
    id_departamento INT NULL, 
    id_supervisor INT NULL,   
    CONSTRAINT fk_colaboradores_filiais 
        FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
    CONSTRAINT fk_colaboradores_departamentos 
        FOREIGN KEY (id_departamento) REFERENCES departamentos (id_departamento),
    CONSTRAINT fk_colaboradores_supervisor 
        FOREIGN KEY (id_supervisor) REFERENCES colaboradores (id_colaborador)
);


CREATE TABLE IF NOT EXISTS clientes (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome_cliente VARCHAR(120) NOT NULL,
    documento VARCHAR(18) NOT NULL UNIQUE, -- CPF ou CNPJ sem duplicidade
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    cidade VARCHAR(80) NOT NULL
);



CREATE TABLE IF NOT EXISTS categorias (
    id_categoria INT PRIMARY KEY AUTO_INCREMENT,
    nome_categoria VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS produtos (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    nome_produto VARCHAR(100) NOT NULL UNIQUE,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    CONSTRAINT fk_produtos_categorias 
        FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
);



CREATE TABLE IF NOT EXISTS pedidos (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    id_filial INT NOT NULL,
    id_colaborador INT NOT NULL,
    id_cliente INT NULL, 
    CONSTRAINT fk_pedidos_filiais 
        FOREIGN KEY (id_filial) REFERENCES filiais (id_filial),
    CONSTRAINT fk_pedidos_colaboradores 
        FOREIGN KEY (id_colaborador) REFERENCES colaboradores (id_colaborador),
    CONSTRAINT fk_pedidos_clientes 
        FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
);

CREATE TABLE IF NOT EXISTS itens_pedido (
    id_item_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10, 2) NOT NULL, 
    CONSTRAINT fk_itens_pedidos 
        FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido) ON DELETE CASCADE,
    CONSTRAINT fk_itens_produtos 
        FOREIGN KEY (id_produto) REFERENCES produtos (id_produto)
);



CREATE TABLE IF NOT EXISTS log_auditoria_operacoes (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    data_operacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    rotina VARCHAR(100) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    registros_afetados INT DEFAULT 0,
    usuario VARCHAR(100) NOT NULL DEFAULT (CURRENT_USER())
);
