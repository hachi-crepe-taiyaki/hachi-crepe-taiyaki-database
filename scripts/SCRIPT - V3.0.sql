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
CREATE TABLE IF NOT EXISTS `codigo` (
  `idCodigo` INT NOT NULL AUTO_INCREMENT,
  `codigo` CHAR(6) NOT NULL,
  `status_scan` TINYINT NOT NULL DEFAULT 0,
  `valor` DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (`idCodigo`),
  UNIQUE INDEX `uk_codigo` (`codigo` ASC)
) ENGINE = InnoDB;

-- ------------------------------------------------------------------------------
-- Tabela: resgate_selo
-- ------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `resgate_selo` (
  `idResgate` INT NOT NULL AUTO_INCREMENT,
  `fk_codigo` INT NOT NULL,
  `fk_usuario` INT NOT NULL,
  `data_hora` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`idResgate`),
  UNIQUE INDEX `uk_resgate_codigo` (`fk_codigo` ASC),
  INDEX `idx_resgate_selo_usuario` (`fk_usuario` ASC),
  CONSTRAINT `fk_resgate_selo_codigo`
    FOREIGN KEY (`fk_codigo`)
    REFERENCES `codigo` (`idCodigo`)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,
  CONSTRAINT `fk_resgate_selo_usuario`
    FOREIGN KEY (`fk_usuario`)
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
  `fk_usuario` INT NOT NULL,
  PRIMARY KEY (`idResgate`),
  INDEX `idx_resgate_item_usuario` (`fk_usuario` ASC),
  CONSTRAINT `fk_resgate_item_usuario`
    FOREIGN KEY (`fk_usuario`)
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


-- ------------------------------------------------------------------------------
-- Tabela: cartao_fidelidade_concluido
-- Registra cada conclusão de cartão fidelidade pelo cliente
-- ------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `cartao_fidelidade_concluido` (
    `idConclusao` INT NOT NULL AUTO_INCREMENT,
    `fk_usuario` INT NOT NULL,
    `data_conclusao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (`idConclusao`),

    INDEX `idx_cartao_concluido_usuario` (`fk_usuario`),

    CONSTRAINT `fk_cartao_concluido_usuario`
        FOREIGN KEY (`fk_usuario`)
        REFERENCES `usuario` (`idUsuario`)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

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
FROM `codigo`
WHERE `valor` >= 40.00
WITH CHECK OPTION;
-- ==============================


-- ==============================
-- View de Códigos disponíveis (ainda não usados)
-- Apoia POST /api/usuarios/{id}/selos
-- Validar:  SELECT idCodigo FROM vw_codigo_disponivel WHERE codigo = ?;
-- Consumir: UPDATE vw_codigo_disponivel SET statusScan = 1 WHERE codigo = ?;  (0 linhas afetadas = inexistente ou já usado)
-- ==============================
CREATE OR REPLACE VIEW `vw_codigo_disponivel` AS
SELECT `idCodigo`, `codigo`, `valor`, `status_scan`
FROM `codigo`
WHERE `status_scan` = 0;
-- ==============================


-- ==============================
-- View para Registro de selo
-- POST /api/usuarios/{id}/selos
-- Uso: INSERT INTO vw_resgate_selo (fk_codigo, fk_usuario) VALUES (?, ?);
-- Rodar junto, na mesma transação: consumir o código (vw_codigo_disponivel)
-- e somar o selo: UPDATE vw_usuario_selos SET selos = selos + 1 WHERE idUsuario = ?;
-- ==============================
CREATE OR REPLACE VIEW `vw_resgate_selo` AS
SELECT `fk_codigo`, `fk_usuario`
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
-- Uso: INSERT INTO vw_resgate_item (fk_usuario) VALUES (?);
-- Rodar junto, na mesma transação, o débito de 12 selos (vw_usuario_selos).
-- ==============================
CREATE OR REPLACE VIEW `vw_resgate_item` AS
SELECT `fk_usuario`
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


-- ====================== VIEWS DASHBOARD ======================

-- ==============================================================================
-- VIEWS - DASHBOARD HACHI
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- View: vw_dash_compras
-- Objetivo: Centralizar as informações das compras realizadas pelos clientes.
-- Relaciona resgate_selo, codigo e usuario.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_compras AS
SELECT
    rs.idResgate,
    rs.fk_usuario AS idUsuario,
    u.nome AS nomeCliente,
    rs.fk_codigo AS idCodigo,
    c.valor,
    rs.data_hora,
    DATE(rs.data_hora) AS data_compra,
    DAYOFWEEK(rs.data_hora) AS dia_semana,
    HOUR(rs.data_hora) AS hora
FROM resgate_selo rs
INNER JOIN codigo c
    ON c.idCodigo = rs.fk_codigo
INNER JOIN usuario u
    ON u.idUsuario = rs.fk_usuario
WHERE u.funcao = 0;


-- ------------------------------------------------------------------------------
-- View: vw_dash_feedbacks
-- Objetivo: Disponibilizar avaliações e comentários dos clientes.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_feedbacks AS
SELECT
    f.idFeedback,
    f.nota,
    f.comentario,
    f.data_hora,
    f.fk_usuario AS idUsuario,
    u.nome AS nomeCliente
FROM feedback f
INNER JOIN usuario u
    ON u.idUsuario = f.fk_usuario
WHERE u.funcao = 0;

-- KPI nota média
SELECT ROUND(AVG(nota), 2) AS nota_media
FROM vw_dash_feedbacks
WHERE data_hora >= ?
  AND data_hora < ?;
  
-- KPI de avaliação positiva (maior ou igual a 3)
SELECT
	ROUND(
        100.0 * SUM(CASE WHEN nota > 3 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS percentual_positivas
FROM vw_dash_feedbacks
WHERE data_hora >= ?
  AND data_hora < ?;
  

-- ------------------------------------------------------------------------------
-- View: vw_dash_ticket_diario
-- Objetivo: Apresentar o ticket médio por dia.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_ticket_diario AS
SELECT
    data_compra,
    COUNT(*) AS quantidade_compras,
    ROUND(AVG(valor), 2) AS ticket_medio,
    ROUND(SUM(valor), 2) AS valor_total
FROM vw_dash_compras
GROUP BY data_compra;

-- Consulta para filtros de 7 ou 30 dias
SELECT * FROM vw_dash_ticket_diario
	WHERE data_compra >= ? AND data_compra < ?
		ORDER BY data_compra;
        
-- Consulta para tabela de feedback filtrando por nota
SELECT * FROM vw_dash_feedbacks 
	WHERE nota = ? ORDER BY data_hora DESC;
    

-- ------------------------------------------------------------------------------
-- View: vw_dash_novos_clientes
-- Objetivo: Disponibilizar os cadastros dos clientes.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_novos_clientes AS
SELECT
    idUsuario,
    nome,
    criado_em,
    dt_nasc,
    cidade,
    regiao
FROM usuario
WHERE funcao = 0;

-- Consulta para novos clientes
SELECT COUNT(*) AS novos_clientes FROM vw_dash_novos_clientes
	WHERE criado_em >= ? AND criado_em < ?;
    

-- ------------------------------------------------------------------------------
-- View: vw_dash_cartoes_concluidos
-- Objetivo: Consultar o histórico de cartões fidelidade concluídos.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_cartoes_concluidos AS
SELECT
    cc.idConclusao,
    cc.fk_usuario AS idUsuario,
    u.nome AS nomeCliente,
    cc.data_conclusao
FROM cartao_fidelidade_concluido cc
INNER JOIN usuario u
    ON u.idUsuario = cc.fk_usuario
WHERE u.funcao = 0;

-- Consulta para KPI cartões concluidos
SELECT COUNT(*) AS cartoes_concluidos FROM vw_dash_cartoes_concluidos
	WHERE data_conclusao >= ? AND data_conclusao < ?;
    

-- ------------------------------------------------------------------------------
-- View: vw_dash_frequencia_clientes
-- Objetivo: Apresentar a quantidade de visitas por cliente.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_frequencia_clientes AS
SELECT
    idUsuario,
    nomeCliente,
    COUNT(*) AS quantidade_visitas,
    MIN(data_hora) AS primeira_visita,
    MAX(data_hora) AS ultima_visita
FROM vw_dash_compras
GROUP BY idUsuario, nomeCliente;

-- Consulta para calcular o percentual de clientes que voltaram
SELECT
    ROUND(
        100.0 * SUM(
            CASE WHEN visitas >= 2 THEN 1 ELSE 0 END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS percentual_clientes_recorrentes
FROM (
    SELECT
        idUsuario,
        COUNT(*) AS visitas
    FROM vw_dash_compras
    WHERE data_hora >= ?
      AND data_hora < ?
    GROUP BY idUsuario
) AS frequencia;


-- ------------------------------------------------------------------------------
-- View: vw_dash_origem_clientes
-- Objetivo: Apresentar a distribuição de clientes por localidade.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_origem_clientes AS
SELECT
    COALESCE(
        NULLIF(regiao, ''),
        NULLIF(cidade, ''),
        'Não informado'
    ) AS localidade,
    COUNT(*) AS quantidade_clientes
FROM usuario
WHERE funcao = 0
GROUP BY
    COALESCE(
        NULLIF(regiao, ''),
        NULLIF(cidade, ''),
        'Não informado'
    );

-- Consulta para o gráfico com as cinco principais localidades
SELECT
    localidade,
    quantidade_clientes,
    ROUND(
        100.0 * quantidade_clientes /
        NULLIF(SUM(quantidade_clientes) OVER (), 0),
        2
    ) AS percentual
FROM vw_dash_origem_clientes
ORDER BY quantidade_clientes DESC
LIMIT 5;


-- ------------------------------------------------------------------------------
-- View: vw_dash_horarios_visitas
-- Objetivo: Apresentar a intensidade das visitas por dia e horário.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_horarios_visitas AS
SELECT
    dia_semana,
    CASE dia_semana
        WHEN 1 THEN 'Domingo'
        WHEN 2 THEN 'Segunda-feira'
        WHEN 3 THEN 'Terça-feira'
        WHEN 4 THEN 'Quarta-feira'
        WHEN 5 THEN 'Quinta-feira'
        WHEN 6 THEN 'Sexta-feira'
        WHEN 7 THEN 'Sábado'
    END AS nome_dia,
    hora,
    COUNT(*) AS quantidade_visitas
FROM vw_dash_compras
GROUP BY dia_semana, hora;


-- Consulta para gráfico de mapa de calor da visita de clientes
SELECT * FROM vw_dash_horarios_visitas
	ORDER BY dia_semana, hora;


-- ------------------------------------------------------------------------------
-- View: vw_dash_perfil_clientes
-- Objetivo: Disponibilizar os dados dos clientes para filtros e listagem.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dash_perfil_clientes AS
SELECT
    u.idUsuario,
    u.nome,
    u.telefone,

    TIMESTAMPDIFF(
        YEAR,
        u.dt_nasc,
        CURDATE()
    ) AS idade,

    u.cidade,

    COALESCE(
        NULLIF(u.regiao, ''),
        NULLIF(u.cidade, ''),
        'Não informado'
    ) AS regiao,

    COALESCE(c.quantidade_compras, 0) AS quantidade_visitas,

    COALESCE(c.valor_total, 0) AS valor_total_gasto,

    COALESCE(c.ticket_medio, 0) AS ticket_medio,

    c.ultima_compra

FROM usuario u

LEFT JOIN (
    SELECT
        idUsuario,
        COUNT(*) AS quantidade_compras,
        SUM(valor) AS valor_total,
        AVG(valor) AS ticket_medio,
        MAX(data_hora) AS ultima_compra
    FROM vw_dash_compras
    GROUP BY idUsuario
) c
    ON c.idUsuario = u.idUsuario

WHERE u.funcao = 0;


-- ==============================================================================
-- DADOS DE TESTE - DASHBOARD HACHI
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. USUÁRIOS
-- ------------------------------------------------------------------------------

INSERT IGNORE INTO usuario
(nome, email, senha, telefone, criado_em, status_usuario,
 funcao, dt_nasc, cidade, regiao, selos)
VALUES
('Ana Oliveira', 'teste.ana@hachi.com', 'senha_teste',
 '11987654321', '2026-10-25 10:00:00', 1, 0,
 '2000-05-15', 'São Paulo', 'Liberdade', 0),

('Bruno Santos', 'teste.bruno@hachi.com', 'senha_teste',
 '11987654322', '2026-11-05 11:00:00', 1, 0,
 '1998-08-20', 'São Paulo', 'Aclimação', 5),

('Carla Mendes', 'teste.carla@hachi.com', 'senha_teste',
 '11987654323', '2026-11-12 14:00:00', 1, 0,
 '2003-02-10', 'São Paulo', 'Liberdade', 8),

('Diego Costa', 'teste.diego@hachi.com', 'senha_teste',
 '11987654324', '2026-11-20 16:00:00', 1, 0,
 '1995-11-30', 'São Paulo', 'Vila Mariana', 3);


-- ------------------------------------------------------------------------------
-- 2. CÓDIGOS DE COMPRA
-- Cada código representa uma compra de pelo menos R$ 40,00.
-- ------------------------------------------------------------------------------

INSERT IGNORE INTO codigo (codigo, status_scan, valor)
VALUES
('TST001', 0, 45.00),
('TST002', 0, 60.00),
('TST003', 0, 50.00),
('TST004', 0, 80.00),
('TST005', 0, 40.00),
('TST006', 0, 70.00),
('TST007', 0, 55.00);


-- ------------------------------------------------------------------------------
-- 3. REGISTRO DAS COMPRAS / VISITAS
-- ------------------------------------------------------------------------------

INSERT INTO resgate_selo (fk_codigo, fk_usuario, data_hora)

SELECT c.idCodigo, u.idUsuario, dados.data_hora
FROM (
    SELECT 'TST001' AS codigo, 'teste.ana@hachi.com' AS email,
           '2026-11-01 12:30:00' AS data_hora
    UNION ALL
    SELECT 'TST002', 'teste.ana@hachi.com', '2026-11-08 15:00:00'
    UNION ALL
    SELECT 'TST003', 'teste.ana@hachi.com', '2026-11-15 18:30:00'
    UNION ALL
    SELECT 'TST004', 'teste.bruno@hachi.com', '2026-11-10 13:00:00'
    UNION ALL
    SELECT 'TST005', 'teste.carla@hachi.com', '2026-11-12 16:00:00'
    UNION ALL
    SELECT 'TST006', 'teste.carla@hachi.com', '2026-11-19 19:00:00'
    UNION ALL
    SELECT 'TST007', 'teste.diego@hachi.com', '2026-11-21 14:30:00'
) AS dados

INNER JOIN codigo c
    ON c.codigo = dados.codigo

INNER JOIN usuario u
    ON u.email = dados.email

WHERE NOT EXISTS (
    SELECT 1
    FROM resgate_selo rs
    WHERE rs.fk_codigo = c.idCodigo
);


-- ------------------------------------------------------------------------------
-- 4. FEEDBACKS
-- ------------------------------------------------------------------------------

INSERT INTO feedback (nota, comentario, data_hora, fk_usuario)

SELECT dados.nota, dados.comentario, dados.data_hora, u.idUsuario
FROM (
    SELECT 'teste.ana@hachi.com' AS email,
           5 AS nota, 'Adorei o atendimento!' AS comentario,
           '2026-11-02 13:00:00' AS data_hora
    UNION ALL
    SELECT 'teste.ana@hachi.com',
           4, 'Crepe muito saboroso!',
           '2026-11-09 16:00:00'
    UNION ALL
    SELECT 'teste.bruno@hachi.com',
           2, 'Demorou um pouco para ficar pronto.',
           '2026-11-11 14:00:00'
    UNION ALL
    SELECT 'teste.carla@hachi.com',
           5, 'Experiência excelente!',
           '2026-11-20 19:30:00'
) AS dados

INNER JOIN usuario u
    ON u.email = dados.email

WHERE NOT EXISTS (
    SELECT 1
    FROM feedback f
    WHERE f.fk_usuario = u.idUsuario
      AND f.comentario = dados.comentario
);


-- ------------------------------------------------------------------------------
-- 5. CARTÕES FIDELIDADE CONCLUÍDOS
-- ------------------------------------------------------------------------------

INSERT INTO cartao_fidelidade_concluido
(fk_usuario, data_conclusao)

SELECT u.idUsuario, dados.data_conclusao
FROM (
    SELECT 'teste.ana@hachi.com' AS email,
           '2026-11-05 17:00:00' AS data_conclusao
    UNION ALL
    SELECT 'teste.ana@hachi.com', '2026-11-18 15:00:00'
    UNION ALL
    SELECT 'teste.carla@hachi.com', '2026-11-20 18:00:00'
) AS dados

INNER JOIN usuario u
    ON u.email = dados.email

WHERE NOT EXISTS (
    SELECT 1
    FROM cartao_fidelidade_concluido cc
    WHERE cc.fk_usuario = u.idUsuario
      AND cc.data_conclusao = dados.data_conclusao
);


-- ==============================================================================
-- FIM DOS DADOS DE TESTE
-- ==============================================================================

-- Testando funcionamento das views

SELECT * FROM vw_dash_compras;
SELECT * FROM vw_dash_feedbacks;
SELECT * FROM vw_dash_ticket_diario order by data_compra;
SELECT * FROM vw_dash_novos_clientes;
SELECT * FROM vw_dash_cartoes_concluidos;
SELECT * FROM vw_dash_frequencia_clientes;
SELECT * FROM vw_dash_origem_clientes;
SELECT * FROM vw_dash_horarios_visitas;
SELECT * FROM vw_dash_perfil_clientes;

-- Nota média
SELECT ROUND(AVG(nota), 2) AS nota_media
FROM vw_dash_feedbacks;

SELECT
    ROUND(
        100.0 * SUM(CASE WHEN nota > 3 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS percentual_positivas
FROM vw_dash_feedbacks;

SELECT COUNT(*) AS novos_clientes
FROM vw_dash_novos_clientes
WHERE criado_em >= '2026-11-01'
  AND criado_em < '2026-12-01';


SELECT COUNT(*) AS cartoes_concluidos
FROM vw_dash_cartoes_concluidos
WHERE data_conclusao >= '2026-11-01'
  AND data_conclusao < '2026-12-01';
  
  SELECT
    idUsuario,
    nomeCliente,
    quantidade_visitas
FROM vw_dash_frequencia_clientes
ORDER BY idUsuario;

SELECT *
FROM vw_dash_origem_clientes
ORDER BY quantidade_clientes DESC;

SELECT *
FROM vw_dash_horarios_visitas
ORDER BY dia_semana, hora;