DROP DATABASE IF EXISTS db_techmart;
CREATE DATABASE db_techmart CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_techmart;

CREATE TABLE regioes (
    id_regiao INT AUTO_INCREMENT PRIMARY KEY,
    nome_regiao VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE departamentos (
    id_departamento INT AUTO_INCREMENT PRIMARY KEY,
    nome_departamento VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome_cliente VARCHAR(150) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    tipo_pessoa ENUM('PF', 'PJ') NOT NULL,
    cidade VARCHAR(100) NOT NULL
);

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome_categoria VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE log_auditoria_operacoes (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_operacao VARCHAR(50) NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    usuario_banco VARCHAR(100) NOT NULL
);

CREATE TABLE filiais (
    id_filial INT AUTO_INCREMENT PRIMARY KEY,
    nome_filial VARCHAR(120) NOT NULL UNIQUE,
    cidade VARCHAR(100) NOT NULL,
    id_regiao INT NOT NULL,
    CONSTRAINT fk_filial_regiao FOREIGN KEY (id_regiao) REFERENCES regioes(id_regiao)
);

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome_produto VARCHAR(150) NOT NULL UNIQUE,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    estoque_atual INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

CREATE TABLE colaboradores (
    id_colaborador INT AUTO_INCREMENT PRIMARY KEY,
    nome_colaborador VARCHAR(150) NOT NULL,
    email_corporativo VARCHAR(150) NOT NULL UNIQUE,
    cargo VARCHAR(100) NOT NULL,
    salario DECIMAL(10, 2) NOT NULL,
    id_filial INT NOT NULL,
    id_departamento INT NULL, -- Pode ser NULL (estagiários/trainees em rotação)
    id_supervisor INT NULL,   -- Pode ser NULL (Diretoria Geral)
    CONSTRAINT fk_colaborador_filial FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    CONSTRAINT fk_colaborador_departamento FOREIGN KEY (id_departamento) REFERENCES departamentos(id_departamento),
    CONSTRAINT fk_colaborador_supervisor FOREIGN KEY (id_supervisor) REFERENCES colaboradores(id_colaborador)
);

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor_total DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    id_filial INT NOT NULL,
    id_colaborador INT NOT NULL,
    id_cliente INT NULL, -- Pode ser NULL (vendas rápidas no balcão sem identificação)
    CONSTRAINT fk_pedido_filial FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    CONSTRAINT fk_pedido_colaborador FOREIGN KEY (id_colaborador) REFERENCES colaboradores(id_colaborador),
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario_praticado DECIMAL(10, 2) NOT NULL,
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
    );