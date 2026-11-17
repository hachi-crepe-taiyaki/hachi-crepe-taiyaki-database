-- ==============================================================================
-- Hachi Crepe e Taiyaki - Script DDL Banco de Dados (Versão 2.2)
-- Equipe H8 - Projeto de Extensão Universitário (SPTech)
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `hachi` 
  DEFAULT CHARACTER SET utf8mb4 
  COLLATE utf8mb4_unicode_ci;

USE `hachi`;

-- ------------------------------------------------------------------------------
-- Tabela: categoria
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `categoria` (
  `idCategoria` INT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(45) NOT NULL,
  `descricao` VARCHAR(255) NULL,
  PRIMARY KEY (`idCategoria`),
  UNIQUE INDEX `uk_categoria_nome` (`nome` ASC)
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: produto
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `produto` (
  `idProduto` INT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(100) NOT NULL,
  `descricao` VARCHAR(255) NULL,
  `preco` DECIMAL(5,2) NOT NULL,
  `imagem_url` VARCHAR(255) NULL,
  `disponivel` TINYINT NOT NULL DEFAULT 1,
  `fk_categoria` INT NOT NULL,
  PRIMARY KEY (`idProduto`),
  INDEX `idx_produto_categoria` (`fk_categoria` ASC),
  CONSTRAINT `fk_produto_categoria`
    FOREIGN KEY (`fk_categoria`)
    REFERENCES `categoria` (`idCategoria`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: usuario
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `usuario` (
  `idUsuario` INT NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `senha` VARCHAR(255) NOT NULL,
  `telefone` CHAR(11) NULL,
  `criado_em` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `atualizado_em` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `status_usuario` TINYINT NOT NULL DEFAULT 1,
  `funcao` TINYINT(3) NOT NULL DEFAULT 0,
  `dt_nasc` DATE NULL,
  `cidade` VARCHAR(100) NULL,
  `regiao` VARCHAR(100) NULL,
  `selos` INT NOT NULL DEFAULT 0,
  PRIMARY KEY (`idUsuario`),
  UNIQUE INDEX `uk_usuario_email` (`email` ASC)
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: Codigo
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `Codigo` (
  `idCodigos` INT NOT NULL AUTO_INCREMENT,
  `codigo` CHAR(6) NOT NULL,
  `statusScan` TINYINT NOT NULL DEFAULT 0,
  `valor` DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (`idCodigos`),
  UNIQUE INDEX `uk_codigo` (`codigo` ASC)
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: resgate_selo
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `resgate_selo` (
  `idResgate` INT NOT NULL AUTO_INCREMENT,
  `Codigos_idCodigos` INT NOT NULL,
  `usuario_idUsuario` INT NOT NULL,
  `data_hora` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`idResgate`),
  UNIQUE INDEX `uk_resgate_codigo` (`Codigos_idCodigos` ASC),
  INDEX `idx_resgate_selo_usuario` (`usuario_idUsuario` ASC),
  CONSTRAINT `fk_resgate_selo_codigo`
    FOREIGN KEY (`Codigos_idCodigos`)
    REFERENCES `Codigo` (`idCodigos`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_resgate_selo_usuario`
    FOREIGN KEY (`usuario_idUsuario`)
    REFERENCES `usuario` (`idUsuario`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: resgate_item
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `resgate_item` (
  `idResgate` INT NOT NULL AUTO_INCREMENT,
  `data_resgate` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `usuario_idUsuario` INT NOT NULL,
  PRIMARY KEY (`idResgate`),
  INDEX `idx_resgate_item_usuario` (`usuario_idUsuario` ASC),
  CONSTRAINT `fk_resgate_item_usuario`
    FOREIGN KEY (`usuario_idUsuario`)
    REFERENCES `usuario` (`idUsuario`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: feedback
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `feedback` (
  `idFeedback` INT NOT NULL AUTO_INCREMENT,
  `nota` INT NOT NULL,
  `comentario` VARCHAR(255) NULL,
  `data_hora` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fk_usuario` INT NOT NULL,
  PRIMARY KEY (`idFeedback`),
  INDEX `idx_feedback_usuario` (`fk_usuario` ASC),
  CONSTRAINT `fk_feedback_usuario`
    FOREIGN KEY (`fk_usuario`)
    REFERENCES `usuario` (`idUsuario`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `chk_feedback_nota`
    CHECK (`nota` BETWEEN 0 AND 5)
) ENGINE = InnoDB;

-- ====================================================

-- ==============================================================================
-- USUÁRIOS
-- ==============================================================================

-- ==============================
-- View para Cadastro de usuário
-- POST /api/usuarios
-- Uso: INSERT INTO vw_usuario_cadastro (nome, email, senha, telefone, dt_nasc, cidade, regiao) VALUES (...);
-- funcao (0 = cliente), status_usuario (1 = ativo) e selos (0) assumem o DEFAULT da tabela.
-- A senha deve chegar já com hash BCrypt (feito pela API). E-mail duplicado é barrado pelo UNIQUE.
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_cadastro` AS
SELECT `nome`, `email`, `senha`, `telefone`, `dt_nasc`, `cidade`, `regiao`
FROM `usuario`;
-- ==============================


-- ==============================
-- View para Listagem de usuários (sem a senha)
-- GET /api/usuarios
-- Uso: SELECT * FROM vw_usuario_lista WHERE (filtros opcionais: email/nome LIKE, telefone LIKE, dt_nasc, cidade, regiao);
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_lista` AS
SELECT `idUsuario`, `nome`, `email`, `telefone`, `criado_em`, `atualizado_em`,
       `status_usuario`, `funcao`, `dt_nasc`, `cidade`, `regiao`, `selos`
FROM `usuario`;
-- ==============================


-- ==============================
-- View para Login (somente usuários ativos)
-- POST /api/usuarios/login
-- Uso: SELECT * FROM vw_usuario_login WHERE email = ?;  (a API compara a senha com BCrypt e gera o JWT)
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_login` AS
SELECT `idUsuario`, `nome`, `email`, `senha`, `funcao`
FROM `usuario`
WHERE `status_usuario` = 1;
-- ==============================


-- ==============================
-- View para Atualização de usuário
-- PUT /api/usuarios/{id}
-- Uso: UPDATE vw_usuario_atualizacao SET nome = ?, ... WHERE idUsuario = ?;
-- funcao, status_usuario e selos não aparecem aqui, então não podem ser alterados por este caminho.
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_atualizacao` AS
SELECT `idUsuario`, `nome`, `email`, `senha`, `telefone`, `dt_nasc`, `cidade`, `regiao`
FROM `usuario`;
-- ==============================


-- ==============================
-- View para Exclusão (lógica) de usuário
-- DELETE /api/usuarios/{id}
-- Uso: UPDATE vw_usuario_exclusao SET status_usuario = 0 WHERE idUsuario = ?;
-- Preserva histórico de selos e feedbacks. O atualizado_em é preenchido sozinho pela tabela.
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_exclusao` AS
SELECT `idUsuario`, `status_usuario`
FROM `usuario`;
-- ==============================


-- ==============================================================================
-- FEEDBACKS
-- ==============================================================================

-- ==============================
-- View para Cadastro de feedback
-- POST /api/usuarios/feedback
-- Uso: INSERT INTO vw_feedback_cadastro (nota, comentario, fk_usuario) VALUES (?, ?, ?);
-- data_hora usa o DEFAULT; a nota (0 a 5) é validada pelo CHECK da tabela.
-- ==============================
CREATE OR REPLACE VIEW `vw_feedback_cadastro` AS
SELECT `nota`, `comentario`, `fk_usuario`
FROM `feedback`;
-- ==============================


-- ==============================
-- View para Listagem de feedbacks (mais recentes primeiro)
-- GET /api/feedbacks
-- Uso: SELECT * FROM vw_feedback_lista WHERE idUsuario = ? AND data_hora >= ? AND data_hora < ?;  (filtros opcionais)
-- ==============================
CREATE OR REPLACE VIEW `vw_feedback_lista` AS
SELECT `idFeedback`, `nota`, `comentario`, `data_hora`, `fk_usuario` AS `idUsuario`
FROM `feedback`
ORDER BY `data_hora` DESC;
-- ==============================


-- ==============================================================================
-- CÓDIGOS, SELOS E RESGATE DE ITEM
-- ==============================================================================

-- ==============================
-- View para Geração de código (funcionário)
-- POST /api/codigos/gerar
-- Uso: INSERT INTO vw_codigo_gerar (codigo, valor) VALUES (?, ?);
-- O CHECK OPTION garante a regra de compra mínima de R$ 40,00. statusScan nasce 0 (não usado).
-- O código de 6 caracteres é gerado pela API.
-- ==============================
CREATE OR REPLACE VIEW `vw_codigo_gerar` AS
SELECT `codigo`, `valor`
FROM `Codigo`
WHERE `valor` >= 40.00
WITH CHECK OPTION;
-- ==============================


-- ==============================
-- View de Códigos disponíveis (ainda não usados)
-- Apoia POST /api/usuarios/{id}/selos
-- Validar:  SELECT idCodigos FROM vw_codigo_disponivel WHERE codigo = ?;
-- Consumir: UPDATE vw_codigo_disponivel SET statusScan = 1 WHERE codigo = ?;  (0 linhas afetadas = inexistente ou já usado)
-- ==============================
CREATE OR REPLACE VIEW `vw_codigo_disponivel` AS
SELECT `idCodigos`, `codigo`, `valor`, `statusScan`
FROM `Codigo`
WHERE `statusScan` = 0;
-- ==============================


-- ==============================
-- View para Registro de selo
-- POST /api/usuarios/{id}/selos
-- Uso: INSERT INTO vw_resgate_selo (Codigos_idCodigos, usuario_idUsuario) VALUES (?, ?);
-- Rodar junto, na mesma transação: consumir o código (vw_codigo_disponivel)
-- e somar o selo: UPDATE vw_usuario_selos SET selos = selos + 1 WHERE idUsuario = ?;
-- ==============================
CREATE OR REPLACE VIEW `vw_resgate_selo` AS
SELECT `Codigos_idCodigos`, `usuario_idUsuario`
FROM `resgate_selo`;
-- ==============================


-- ==============================
-- View de Selos do usuário (somente usuários ativos)
-- Apoia POST /api/usuarios/{id}/selos e POST /api/usuarios/{id}/resgatarItem
-- Consultar: SELECT selos FROM vw_usuario_selos WHERE idUsuario = ?;
-- Debitar:   UPDATE vw_usuario_selos SET selos = selos - 12 WHERE idUsuario = ? AND selos >= 12;
--            (0 linhas afetadas = usuário inativo ou sem os 12 selos necessários)
-- ==============================
CREATE OR REPLACE VIEW `vw_usuario_selos` AS
SELECT `idUsuario`, `selos`
FROM `usuario`
WHERE `status_usuario` = 1;
-- ==============================


-- ==============================
-- View para Resgate de item grátis
-- POST /api/usuarios/{id}/resgatarItem
-- Uso: INSERT INTO vw_resgate_item (usuario_idUsuario) VALUES (?);
-- Rodar junto, na mesma transação, o débito de 12 selos (vw_usuario_selos).
-- ==============================
CREATE OR REPLACE VIEW `vw_resgate_item` AS
SELECT `usuario_idUsuario`
FROM `resgate_item`;
-- ==============================


-- ==============================================================================
-- PRODUTOS
-- ==============================================================================

-- ==============================
-- View para Listagem / Busca de produtos (com a categoria)
-- GET /api/produtos  e  GET /api/produtos/{id}
-- Uso: SELECT * FROM vw_produto_lista;   ou   ... WHERE idProduto = ?;
-- ==============================
CREATE OR REPLACE VIEW `vw_produto_lista` AS
SELECT p.`idProduto`, p.`nome`, p.`descricao`, p.`preco`, p.`imagem_url`, p.`disponivel`,
       p.`fk_categoria` AS `idCategoria`, c.`nome` AS `nomeCategoria`
FROM `produto` p
JOIN `categoria` c ON c.`idCategoria` = p.`fk_categoria`
ORDER BY p.`nome` ASC;
-- ==============================


-- ==============================
-- View para Cadastro, Atualização e Exclusão de produto (administrador)
-- POST /api/produtos  |  PUT /api/produtos/{id}  |  DELETE /api/produtos/{id}
-- Uso: INSERT INTO vw_produto_gerenciar (nome, descricao, preco, imagem_url, disponivel, fk_categoria) VALUES (...);
--      UPDATE vw_produto_gerenciar SET ... WHERE idProduto = ?;
--      DELETE FROM vw_produto_gerenciar WHERE idProduto = ?;
-- ==============================
CREATE OR REPLACE VIEW `vw_produto_gerenciar` AS
SELECT `idProduto`, `nome`, `descricao`, `preco`, `imagem_url`, `disponivel`, `fk_categoria`
FROM `produto`;
-- ==============================


-- ==============================================================================
-- CATEGORIAS
-- ==============================================================================

-- ==============================
-- View para Listagem / Busca de categorias
-- GET /api/categorias  e  GET /api/categorias/{id}
-- Uso: SELECT * FROM vw_categoria_lista;   ou   ... WHERE idCategoria = ?;
-- ==============================
CREATE OR REPLACE VIEW `vw_categoria_lista` AS
SELECT `idCategoria`, `nome`, `descricao`
FROM `categoria`;
-- ==============================


-- ==============================
-- View para Cadastro, Atualização e Exclusão de categoria (administrador)
-- POST /api/categorias  |  PUT /api/categorias/{id}  |  DELETE /api/categorias/{id}
-- Uso: INSERT INTO vw_categoria_gerenciar (nome, descricao) VALUES (?, ?);
--      DELETE FROM vw_categoria_gerenciar WHERE idCategoria = ?;
-- O DELETE falha se houver produtos na categoria (FK com ON DELETE RESTRICT), igual à regra da API.
-- ==============================
CREATE OR REPLACE VIEW `vw_categoria_gerenciar` AS
SELECT `idCategoria`, `nome`, `descricao`
FROM `categoria`;
-- ==============================