-- SCRIPT BANCO DE DADOS
CREATE DATABASE DataBus;

USE DataBus;

CREATE TABLE empresa (
    id_empresa INT PRIMARY KEY AUTO_INCREMENT,
    cnpj CHAR(18) NOT NULL UNIQUE,
    codigo_verificacao CHAR(6) NOT NULL UNIQUE,
    razao_social VARCHAR(100) NOT NULL,
    nome_fantasia VARCHAR(60) NOT NULL
);

CREATE TABLE usuario (
    id_usuario INT AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(30) NOT NULL,
    tipo_perfil VARCHAR(45) NOT NULL,
    fk_empresa INT NOT NULL,
    fk_adm INT NOT NULL,
    PRIMARY KEY (id_usuario, fk_empresa),
    CONSTRAINT fk_usuario_empresa FOREIGN KEY (fk_empresa)
        REFERENCES empresa(id_empresa)
);

CREATE TABLE linha (
    id_linha INT AUTO_INCREMENT,
    codigo CHAR(7) NOT NULL UNIQUE,
    nome VARCHAR(45) NOT NULL,
    total_passageiros INT NOT NULL,
    regiao VARCHAR(45),
    fk_empresa INT NOT NULL,
    PRIMARY KEY (id_linha, fk_empresa),
    CONSTRAINT ch_regiao CHECK (regiao IN ('Intermunicipal', 'Municipal')),
    CONSTRAINT fk_linha_empresa FOREIGN KEY (fk_empresa)
        REFERENCES empresa(id_empresa)
);

CREATE TABLE onibus (
    id_onibus INT AUTO_INCREMENT,
    placa CHAR(7) NOT NULL UNIQUE,
    capacidade_maxima INT NOT NULL,
    status_onibus VARCHAR(45) NOT NULL,
    fk_empresa INT NOT NULL,
    PRIMARY KEY (id_onibus, fk_empresa),
    CONSTRAINT ch_status_onibus CHECK (status_onibus IN ('Ativo', 'Manutencao', 'Desativado')),
    CONSTRAINT fk_onibus_empresa FOREIGN KEY (fk_empresa)
    REFERENCES empresa(id_empresa)
);

CREATE TABLE viagem (
    id_viagem INT AUTO_INCREMENT,
    dt_viagem DATE NOT NULL,
    dt_hora_inicio DATETIME,
    dt_hora_fim DATETIME,
    operacao_atual VARCHAR(45),
    qtd_pontos INT,
    qtd_parada INT,
    fk_linha INT NOT NULL,
    fk_onibus INT NOT NULL,
    PRIMARY KEY (id_viagem, fk_linha, fk_onibus),
    CONSTRAINT fk_viagem_linha FOREIGN KEY (fk_linha)
        REFERENCES linha(id_linha),
    CONSTRAINT fk_viagem_onibus FOREIGN KEY (fk_onibus)
        REFERENCES onibus(id_onibus)
);

CREATE TABLE sensor (
    id_sensor INT AUTO_INCREMENT,
    modelo VARCHAR(10),
    tipo_sensor VARCHAR(10),
    data_instalacao DATE,
    status_sensor VARCHAR(20) NOT NULL,
    fk_onibus INT NOT NULL,
    PRIMARY KEY (id_sensor, fk_onibus),
    CONSTRAINT ch_status_sensor CHECK (status_sensor IN ('Ativo', 'Manutencao', 'Desativado')),
    CONSTRAINT fk_sensor_onibus FOREIGN KEY (fk_onibus)
        REFERENCES onibus(id_onibus)
);

CREATE TABLE registro_sensor (
    id_registro INT AUTO_INCREMENT,
    movimento_entrada TINYINT NOT NULL,
    movimento_saida TINYINT,
    data_hora DATETIME DEFAULT CURRENT_TIMESTAMP,
    fk_sensor INT NOT NULL,
    PRIMARY KEY (id_registro, fk_sensor),
    CONSTRAINT fk_registro_sensor FOREIGN KEY (fk_sensor)
		REFERENCES sensor(id_sensor)
);

INSERT INTO empresa (cnpj, codigo_verificacao, razao_social, nome_fantasia) VALUES
('00.000.000/0001-91', 'A7K9Q2', 'Mobi Brasil Mobilidade Urbana Ltda.', 'Mobi Brasil'),
('00.121.011/0041-31', 'M4X8P1', 'São Paulo Transporte S/A', 'SPTrans'),
('00.011.011/0011-11', 'R6T3Z9', 'Viação Mobi Rios S.A.', 'MobiRio'),
('12.713.901/1021-51', 'B2N7L5', 'Transcon Transportes e Concessões S.A.', 'TransCon');

-- A Ana (SPTrans) é cadastrada pelo administrador da própria SPTrans
INSERT INTO usuario (nome, email, senha, tipo_perfil, fk_empresa, fk_adm) VALUES
('João Pereira', 'joao@mobibrasil.com.br', 'Admin123', 'Administrador', 1, 1),
('Carlos Lima', 'carlos@sptrans.com.br', 'Admin456', 'Administrador', 2, 2),
('Ana Souza', 'ana@sptrans.com.br', 'Operador789', 'Operador', 2, 2);


-- Ônibus 1 e 2: Capacidade 100
INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('ABC1134', 100, 'Ativo', 1),
('CBA1234', 100, 'Ativo', 1);
-- Ônibus 3, 4 e 5: Capacidade 120
INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('XYZ9876', 120, 'Ativo', 2),
('BRA4E22', 120, 'Ativo', 2),
('BRA5F33', 120, 'Ativo', 2);


-- LINHAS
-- Linha 1 (30 passageiros / ônibus 1, capacidade 100 = 30%) -> Baixa ocupação (< 35%)
INSERT INTO linha (codigo, nome, total_passageiros, regiao, fk_empresa) VALUES
('8144-22', 'Penha - Ipanema', 30, 'Intermunicipal', 1),
-- Linha 2 (32 passageiros / ônibus 2, capacidade 100 = 32%) -> Baixa ocupação
('607C-10', 'Jardim Miriam - Itaim Bibi', 32, 'Intermunicipal', 1),
-- Linha 3 (90 passageiros / ônibus 3, capacidade 120 = 75%) -> Atenção (60% a 85%)
('1721-10', 'Parque Edu Chaves - Metro', 90, 'Municipal', 2),
-- Linha 4 (105 passageiros / ônibus 4, capacidade 120 = 87.5%) -> Alta ocupação (> 85%)
('2019-AC', 'União - Serra', 105, 'Municipal', 2),
-- Linha 5 (110 passageiros / ônibus 5, capacidade 120 = 91.7%) -> Alta ocupação
('3016-21', 'Guaianases - Terminal', 110, 'Municipal', 2);


-- OPERAÇÕES (cada ônibus em uma linha da própria empresa)
INSERT INTO viagem (dt_viagem, fk_linha, fk_onibus) VALUES
('2026-09-28', 1, 1),
('2026-09-28', 2, 2),
('2026-09-28', 3, 3),
('2026-09-28', 4, 4),
('2026-09-28', 5, 5);

-- OPERAÇÕES DOS 7 DIAS ANTERIORES (21 a 27/09), usadas no comparativo histórico da KPI 4
-- Seg a sex (21 a 25): linhas 1, 2, 3 e 4 | Sáb e dom (26 e 27): linhas 1, 2 e 3
INSERT INTO viagem (dt_viagem, fk_linha, fk_onibus) VALUES
('2026-09-21', 1, 1), ('2026-09-21', 2, 2), ('2026-09-21', 3, 3), ('2026-09-21', 4, 4),
('2026-09-22', 1, 1), ('2026-09-22', 2, 2), ('2026-09-22', 3, 3), ('2026-09-22', 4, 4),
('2026-09-23', 1, 1), ('2026-09-23', 2, 2), ('2026-09-23', 3, 3), ('2026-09-23', 4, 4),
('2026-09-24', 1, 1), ('2026-09-24', 2, 2), ('2026-09-24', 3, 3), ('2026-09-24', 4, 4),
('2026-09-25', 1, 1), ('2026-09-25', 2, 2), ('2026-09-25', 3, 3), ('2026-09-25', 4, 4),
('2026-09-26', 1, 1), ('2026-09-26', 2, 2), ('2026-09-26', 3, 3),
('2026-09-27', 1, 1), ('2026-09-27', 2, 2), ('2026-09-27', 3, 3);


-- SENSORES
INSERT INTO sensor (modelo, data_instalacao, status_sensor, fk_onibus) VALUES
('HC-SR04', '2026-09-21', 'Ativo', 1),
('HC-SR04', '2026-09-21', 'Ativo', 2),
('HC-SR04', '2026-09-21', 'Ativo', 3),
('HC-SR04', '2026-09-21', 'Ativo', 4),
('HC-SR04', '2026-09-21', 'Ativo', 5);


-- REGISTROS DO SENSOR
INSERT INTO registro_sensor (movimento_entrada, data_hora, fk_sensor) VALUES
(1, '2026-09-28 07:10:00', 1),
(1, '2026-09-28 07:15:00', 2),
(1, '2026-09-28 07:20:00', 3),
(1, '2026-09-28 07:25:00', 4);


-- ====== VIEWs (KPI) ====== --

-- 1) Base das KPIs: ocupação de cada viagem finalizada (entradas - saídas no horário da viagem / capacidade)
--    periodo: 'atual' = últimas 4 semanas | 'anterior' = as 4 semanas antes | NULL = fora dos dois
CREATE VIEW vw_ocupacao_viagem AS
SELECT
    linha.fk_empresa,
    linha.regiao,
    linha.id_linha,
    linha.codigo AS 'linha',
    onibus.id_onibus,
    viagem.id_viagem,
    CASE
        WHEN viagem.dt_viagem BETWEEN CURDATE() - INTERVAL 28 DAY AND CURDATE() - INTERVAL 1 DAY THEN 'atual'
        WHEN viagem.dt_viagem BETWEEN CURDATE() - INTERVAL 56 DAY AND CURDATE() - INTERVAL 29 DAY THEN 'anterior'
    END AS 'periodo',
    onibus.capacidade_maxima AS 'capacidade',
    SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)) AS 'passageiros',
    ROUND((SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)))
          / onibus.capacidade_maxima * 100, 1) AS 'ocupacao'
FROM viagem
JOIN linha ON linha.id_linha = viagem.fk_linha
JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
JOIN registro_sensor ON registro_sensor.fk_sensor = sensor.id_sensor
    AND registro_sensor.data_hora BETWEEN viagem.dt_hora_inicio AND viagem.dt_hora_fim
GROUP BY linha.fk_empresa, linha.regiao, linha.id_linha, linha.codigo, onibus.id_onibus,
         viagem.id_viagem, viagem.dt_viagem, onibus.capacidade_maxima;

-- 2) KPI 1: linhas candidatas a origem (cedem 1 ônibus) ou destino (recebem 1 ônibus), por período
CREATE VIEW vw_kpi_remanejamento AS
SELECT
    fk_empresa,
    regiao,
    periodo,
    linha,
    ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) AS 'ocupacao',
    COUNT(DISTINCT id_onibus) AS 'qtd_onibus',
    ROUND(SUM(passageiros) / SUM(capacidade) * 100 * COUNT(DISTINCT id_onibus) / (COUNT(DISTINCT id_onibus) - 1), 1) AS 'ocupacao_menos_1',
    ROUND(SUM(passageiros) / SUM(capacidade) * 100 * COUNT(DISTINCT id_onibus) / (COUNT(DISTINCT id_onibus) + 1), 1) AS 'ocupacao_mais_1',
    CASE WHEN SUM(passageiros) / SUM(capacidade) * 100 > 105 THEN 'Destino' ELSE 'Origem' END AS 'papel'
FROM vw_ocupacao_viagem
WHERE periodo IS NOT NULL
GROUP BY fk_empresa, regiao, periodo, id_linha, linha
HAVING ocupacao > 105 OR (ocupacao < 70 AND ocupacao_menos_1 <= 100);

-- 3) KPI 2: ocupação média de cada linha no período e se está fora da faixa adequada (acima de 75% até 100%)
--    Faixas: baixa < 70% · atenção baixa 70% a 75% · adequada acima de 75% até 100%
--            · atenção alta acima de 100% até 105% · alta acima de 105%
CREATE VIEW vw_kpi_linhas_fora_faixa AS
SELECT
    fk_empresa,
    regiao,
    periodo,
    linha,
    ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) AS 'ocupacao',
    CASE
        WHEN ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) <= 75
          OR ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) > 100 THEN 1
        ELSE 0
    END AS 'fora_faixa'
FROM vw_ocupacao_viagem
WHERE periodo IS NOT NULL
GROUP BY fk_empresa, regiao, periodo, id_linha, linha;

-- 4) KPI 3: cada viagem do período, marcada com 1 quando teve alerta (alta > 105% ou baixa < 70%)
CREATE VIEW vw_kpi_alertas_viagem AS
SELECT
    fk_empresa,
    regiao,
    periodo,
    linha,
    id_onibus,
    id_viagem,
    ocupacao,
    CASE WHEN ocupacao > 105 OR ocupacao < 70 THEN 1 ELSE 0 END AS 'alerta'
FROM vw_ocupacao_viagem
WHERE periodo IS NOT NULL;


-- ====== SIMULAÇÃO SENSOR ====== --

-- sensor 1: ocupação adequada
SELECT
    fk_sensor,
    SUM(movimento_entrada) AS entradas,
    SUM(movimento_saida) AS saidas,
    SUM(movimento_entrada) - SUM(movimento_saida) AS passageiros,
    ROUND(
        (SUM(movimento_entrada) - SUM(movimento_saida)) / 100 * 100, 1
    ) AS percentual_ocupacao
FROM registro_sensor
WHERE fk_sensor = 1
GROUP BY fk_sensor;

-- Sensor 2: alta ocupação
SELECT
    fk_sensor,
    SUM(movimento_entrada) AS entradas,
    SUM(movimento_saida) AS saidas,
    SUM(movimento_entrada) - SUM(movimento_saida) AS passageiros,
    ROUND(
        (SUM(movimento_entrada) - SUM(movimento_saida)) / 100 * 100, 1
    ) AS percentual_ocupacao
FROM registro_sensor
WHERE fk_sensor = 2
GROUP BY fk_sensor;

-- sensor 3: baixa ocupação
SELECT
    fk_sensor,
    SUM(movimento_entrada) AS entradas,
    SUM(movimento_saida) AS saidas,
    SUM(movimento_entrada) - SUM(movimento_saida) AS passageiros,
    ROUND(
        (SUM(movimento_entrada) - SUM(movimento_saida)) / 100 * 100, 1
    ) AS percentual_ocupacao
FROM registro_sensor
WHERE fk_sensor = 3
GROUP BY fk_sensor;


-- ====== FILTRO DE LINHAS POR REGIÃO ====== --

-- Linhas intermunicipais
SELECT
    linha,
    ocupacao,
    CASE
        WHEN ocupacao > 105 THEN 'Alta ocupação'
        WHEN ocupacao > 100 THEN 'Atenção: alta ocupação'
        WHEN ocupacao > 75 THEN 'Ocupação adequada'
        WHEN ocupacao >= 70 THEN 'Atenção: baixa ocupação'
        ELSE 'Baixa ocupação'
    END AS 'faixa'
FROM vw_kpi_linhas_fora_faixa
WHERE regiao = 'Intermunicipal' AND periodo = 'atual';

-- Linhas municipais
SELECT
    linha,
    ocupacao,
    CASE
        WHEN ocupacao > 105 THEN 'Alta ocupação'
        WHEN ocupacao > 100 THEN 'Atenção: alta ocupação'
        WHEN ocupacao > 75 THEN 'Ocupação adequada'
        WHEN ocupacao >= 70 THEN 'Atenção: baixa ocupação'
        ELSE 'Baixa ocupação'
    END AS 'faixa'
FROM vw_kpi_linhas_fora_faixa
WHERE regiao = 'Municipal' AND periodo = 'atual';

-- Dados de teste necessários para os gráficos da DASHBOARD:

INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('JCC3412', 100, 'Ativo', 1),
('LEO6671', 100, 'Ativo', 1),
('FRT2B45', 100, 'Ativo', 1),
('GHK7C21', 100, 'Ativo', 1),
('MNP3D88', 100, 'Ativo', 1),
('QRS9E10', 100, 'Ativo', 1);

INSERT INTO sensor (modelo, data_instalacao, status_sensor, fk_onibus) VALUES
('HC-SR04', '2026-09-21', 'Ativo', 6),
('HC-SR04', '2026-09-21', 'Ativo', 7),
('HC-SR04', '2026-09-21', 'Ativo', 8),
('HC-SR04', '2026-09-21', 'Ativo', 9),
('HC-SR04', '2026-09-21', 'Ativo', 10),
('HC-SR04', '2026-09-21', 'Ativo', 11);

INSERT INTO linha (codigo, nome, total_passageiros, regiao, fk_empresa) VALUES
('8700-10', 'Vila Prudente - Centro', 0, 'Municipal', 1),
('5106-10', 'Jardim Angela - Pinheiros', 0, 'Municipal', 1);

INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 1, 1),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 1, 2),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 2, 6),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 2, 7),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 6, 8),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 6, 9),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 7, 10),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY, CURDATE(), 7, 11);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(44,  0, CURDATE() - INTERVAL 1 DAY, 1),
(46,  0, CURDATE() - INTERVAL 1 DAY, 2),
(46,  0, CURDATE() - INTERVAL 1 DAY, 6),
(50,  0, CURDATE() - INTERVAL 1 DAY, 7),
(106, 0, CURDATE() - INTERVAL 1 DAY, 8),
(110, 0, CURDATE() - INTERVAL 1 DAY, 9),
(110, 0, CURDATE() - INTERVAL 1 DAY, 10),
(114, 0, CURDATE() - INTERVAL 1 DAY, 11);

INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE(), CURDATE(), NULL, 1, 1),
(CURDATE(), CURDATE(), NULL, 1, 2),
(CURDATE(), CURDATE(), NULL, 2, 6),
(CURDATE(), CURDATE(), NULL, 2, 7),
(CURDATE(), CURDATE(), NULL, 6, 8),
(CURDATE(), CURDATE(), NULL, 6, 9),
(CURDATE(), CURDATE(), NULL, 7, 10),
(CURDATE(), CURDATE(), NULL, 7, 11);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(40,  0, NOW() - INTERVAL 4 MINUTE,  1),
(80,  0, NOW() - INTERVAL 17 MINUTE, 2),
(102, 0, NOW() - INTERVAL 6 MINUTE,  6),
(34,  0, NOW() - INTERVAL 40 MINUTE, 7),
(110, 0, NOW() - INTERVAL 3 MINUTE,  8),
(88,  0, NOW() - INTERVAL 5 MINUTE,  9),
(118, 0, NOW() - INTERVAL 2 MINUTE,  10),
(95,  0, NOW() - INTERVAL 8 MINUTE,  11);

INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR,  CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR,  7, 10),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 7, 10),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 7, 10),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 7, 10),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR,  CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR,  7, 10),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 7, 10),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 7, 10),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 7, 10);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(120, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR,  10),
(98,  0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 10),
(122, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 10),
(90,  0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 10),
(118, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR,  10),
(100, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 10),
(125, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 10),
(95,  0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 10);

SELECT * FROM vw_kpi_remanejamento WHERE fk_empresa = 1 AND periodo = 'atual';

-- ====== GRÁFICOS DA DASHBOARD ====== --

-- Gráfico 1: oportunidades de remanejamento
SELECT
    linha,
    papel,
    ocupacao,
    ocupacao_menos_1,
    ocupacao_mais_1
FROM vw_kpi_remanejamento
WHERE fk_empresa = 1 AND periodo = 'atual'
ORDER BY ocupacao;

-- Gráfico 2: monitoramento atual da frota
SELECT
    onibus.placa,
    linha.codigo AS linha,
    onibus.capacidade_maxima AS capacidade,
    SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)) AS passageiros,
    ROUND((SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)))
          / onibus.capacidade_maxima * 100) AS ocupacao,
    MAX(registro_sensor.data_hora) AS ultima_atualizacao
FROM viagem
JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
JOIN linha ON linha.id_linha = viagem.fk_linha
JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
JOIN registro_sensor ON registro_sensor.fk_sensor = sensor.id_sensor
WHERE onibus.fk_empresa = 1
  AND viagem.dt_viagem = CURDATE()
  AND viagem.dt_hora_fim IS NULL
  AND registro_sensor.data_hora >= viagem.dt_hora_inicio
GROUP BY onibus.placa, linha.codigo, onibus.capacidade_maxima
ORDER BY onibus.placa;

-- Gráfico 3: padrão semanal de ocupação de uma linha (uma linha por viagem das últimas 4 semanas)
SELECT
    viagem.dt_viagem,
    viagem.dt_hora_inicio,
    onibus.capacidade_maxima AS capacidade,
    SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)) AS passageiros
FROM viagem
JOIN linha ON linha.id_linha = viagem.fk_linha
JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
JOIN registro_sensor ON registro_sensor.fk_sensor = sensor.id_sensor
    AND registro_sensor.data_hora BETWEEN viagem.dt_hora_inicio AND viagem.dt_hora_fim
WHERE linha.fk_empresa = 1
  AND linha.id_linha = 7
  AND viagem.dt_viagem BETWEEN CURDATE() - INTERVAL 28 DAY AND CURDATE() - INTERVAL 1 DAY
GROUP BY viagem.id_viagem, viagem.dt_viagem, viagem.dt_hora_inicio, onibus.capacidade_maxima
ORDER BY viagem.dt_hora_inicio;

-- Gráfico 3: linhas da empresa para o seletor de linha
SELECT id_linha, codigo, regiao
FROM linha
WHERE fk_empresa = 1
ORDER BY codigo;



-- ====== DADOS DE DEMONSTRAÇÃO DA DASHBOARD (empresa 1) ====== --
-- 6 linhas por região (2 já existiam + 4 novas) e 6 ônibus novos por região, que se revezam entre as linhas.
-- Cada linha tem 30 viagens de 1 hora:
--   últimos 7 dias, às 07h, 12h, 17h e 20h (padrão semanal) + 1 viagem 8 dias atrás (comparativo de 1 semana)
--   + 1 viagem 29 dias atrás (comparativo de 4 semanas). Cada viagem tem 1 registro com os passageiros.
-- Ocupação média: Municipal   1180-10 38% · 4310-10 45% · 6200-10 58% | 8700-10 109% · 5106-10 112% · 3301-10 117%
--                 Intermunic. 9410-22 36% · 8144-22 42% · 607C-10 55% | 9050-22 109% · 9001-22 114% · 9740-22 116%
-- As 3 vazias de cada região cedem ônibus para as 3 lotadas: 3 oportunidades em cada filtro.

INSERT INTO linha (codigo, nome, total_passageiros, regiao, fk_empresa) VALUES
('1180-10', 'Jardim Ângela - Santo Amaro', 0, 'Municipal', 1),
('4310-10', 'Vila Mariana - Lapa', 0, 'Municipal', 1),
('6200-10', 'Santana - Butantã', 0, 'Municipal', 1),
('3301-10', 'Itaquera - Brás', 0, 'Municipal', 1),
('9410-22', 'Mauá - Ipiranga', 0, 'Intermunicipal', 1),
('9050-22', 'Osasco - Barra Funda', 0, 'Intermunicipal', 1),
('9001-22', 'Guarulhos - Tietê', 0, 'Intermunicipal', 1),
('9740-22', 'Barueri - Barra Funda', 0, 'Intermunicipal', 1);

-- ônibus 12 a 17 (municipais) e 18 a 23 (intermunicipais)
INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('DBM0001', 100, 'Ativo', 1), ('DBM0002', 100, 'Ativo', 1), ('DBM0003', 100, 'Ativo', 1), ('DBM0004', 100, 'Ativo', 1), ('DBM0005', 100, 'Ativo', 1), ('DBM0006', 100, 'Ativo', 1),
('DBI0001', 100, 'Ativo', 1), ('DBI0002', 100, 'Ativo', 1), ('DBI0003', 100, 'Ativo', 1), ('DBI0004', 100, 'Ativo', 1), ('DBI0005', 100, 'Ativo', 1), ('DBI0006', 100, 'Ativo', 1);

INSERT INTO sensor (modelo, data_instalacao, status_sensor, fk_onibus) VALUES
('HC-SR04', '2026-09-21', 'Ativo', 12), ('HC-SR04', '2026-09-21', 'Ativo', 13), ('HC-SR04', '2026-09-21', 'Ativo', 14), ('HC-SR04', '2026-09-21', 'Ativo', 15), ('HC-SR04', '2026-09-21', 'Ativo', 16), ('HC-SR04', '2026-09-21', 'Ativo', 17),
('HC-SR04', '2026-09-21', 'Ativo', 18), ('HC-SR04', '2026-09-21', 'Ativo', 19), ('HC-SR04', '2026-09-21', 'Ativo', 20), ('HC-SR04', '2026-09-21', 'Ativo', 21), ('HC-SR04', '2026-09-21', 'Ativo', 22), ('HC-SR04', '2026-09-21', 'Ativo', 23);

-- MUNICIPAL: linhas 1180-10 (8), 4310-10 (9), 6200-10 (10), 8700-10 (6), 5106-10 (7), 3301-10 (11)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 8, 13), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 8, 14),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 8, 15), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 8, 16),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 8, 14), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 8, 15),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 8, 16), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 8, 17),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 8, 15), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 8, 16),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 8, 17), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 8, 12),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 8, 16), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 8, 17),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 8, 12), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 8, 13),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 8, 17), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 8, 12),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 8, 13), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 8, 14),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 8, 12), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 8, 13),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 8, 14), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 8, 15),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 8, 13), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 8, 14),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 8, 15), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 8, 16),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 8, 14), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 8, 17),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 9, 14), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 9, 15),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 9, 16), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 9, 17),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 9, 15), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 9, 16),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 9, 17), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 9, 12),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 9, 16), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 9, 17),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 9, 12), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 9, 13),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 9, 17), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 9, 12),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 9, 13), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 9, 14),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 9, 12), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 9, 13),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 9, 14), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 9, 15),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 9, 13), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 9, 14),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 9, 15), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 9, 16),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 9, 14), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 9, 15),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 9, 16), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 9, 17),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 9, 15), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 9, 12),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 10, 15), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 10, 16),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 10, 17), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 10, 12),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 10, 16), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 10, 17),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 10, 12), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 10, 13),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 10, 17), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 10, 12),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 10, 13), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 10, 14),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 10, 12), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 10, 13),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 10, 14), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 10, 15),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 10, 13), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 10, 14),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 10, 15), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 10, 16),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 10, 14), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 10, 15),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 10, 16), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 10, 17),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 10, 15), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 10, 16),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 10, 17), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 10, 12),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 10, 16), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 10, 13),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 6, 16), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 6, 17),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 6, 12), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 6, 13),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 6, 17), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 6, 12),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 6, 13), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 6, 14),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 6, 12), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 6, 13),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 6, 14), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 6, 15),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 6, 13), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 6, 14),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 6, 15), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 6, 16),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 6, 14), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 6, 15),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 6, 16), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 6, 17),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 6, 15), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 6, 16),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 6, 17), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 6, 12),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 6, 16), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 6, 17),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 6, 12), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 6, 13),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 6, 17), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 6, 14),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 7, 17), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 7, 12),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 7, 13), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 7, 14),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 7, 12), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 7, 13),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 7, 14), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 7, 15),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 7, 13), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 7, 14),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 7, 15), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 7, 16),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 7, 14), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 7, 15),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 7, 16), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 7, 17),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 7, 15), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 7, 16),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 7, 17), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 7, 12),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 7, 16), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 7, 17),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 7, 12), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 7, 13),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 7, 17), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 7, 12),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 7, 13), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 7, 14),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 7, 12), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 7, 15),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 11, 12), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 11, 13),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 11, 14), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 11, 15),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 11, 13), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 11, 14),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 11, 15), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 11, 16),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 11, 14), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 11, 15),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 11, 16), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 11, 17),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 11, 15), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 11, 16),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 11, 17), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 11, 12),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 11, 16), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 11, 17),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 11, 12), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 11, 13),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 11, 17), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 11, 12),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 11, 13), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 11, 14),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 11, 12), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 11, 13),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 11, 14), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 11, 15),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 11, 13), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 11, 16);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(40, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 13), (34, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 14), (49, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 15), (35, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 16),
(47, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 14), (30, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 15), (45, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 16), (31, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 17),
(43, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 15), (37, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 16), (41, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 17), (27, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 12),
(39, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 16), (33, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 17), (48, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 12), (34, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 13),
(46, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 17), (29, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 12), (44, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 13), (30, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 14),
(42, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 12), (36, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 13), (40, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 14), (37, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 15),
(38, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 13), (32, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 14), (47, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 15), (33, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 16),
(40, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 14), (41, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 17),
(52, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 14), (35, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 15), (51, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 16), (35, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 17),
(48, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 15), (42, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 16), (47, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 17), (42, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 12),
(55, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 16), (38, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 17), (54, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 12), (38, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 13),
(51, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 17), (45, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 12), (50, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 13), (34, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 14),
(47, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 12), (41, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 13), (57, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 14), (41, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 15),
(54, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 13), (37, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 14), (53, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 15), (37, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 16),
(50, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 14), (44, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 15), (49, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 16), (33, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 17),
(41, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 15), (58, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 12),
(61, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 15), (51, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 16), (71, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 17), (51, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 12),
(68, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 16), (47, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 17), (67, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 12), (47, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 13),
(64, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 17), (54, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 12), (63, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 13), (54, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 14),
(60, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 12), (50, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 13), (70, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 14), (50, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 15),
(67, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 13), (46, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 14), (66, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 15), (46, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 16),
(63, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 14), (53, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 15), (62, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 16), (53, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 17),
(70, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 15), (49, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 16), (69, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 17), (49, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 12),
(59, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 16), (83, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 13),
(120, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 16), (98, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 17), (120, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 12), (97, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 13),
(127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 17), (94, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 12), (127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 13), (93, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 14),
(123, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 12), (101, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 13), (123, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 14), (89, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 15),
(119, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 13), (97, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 14), (127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 15), (96, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 16),
(126, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 14), (93, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 15), (126, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 16), (92, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 17),
(122, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 15), (100, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 16), (122, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 17), (88, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 12),
(118, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 16), (96, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 17), (127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 12), (95, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 13),
(112, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 17), (108, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 14),
(127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 17), (95, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 12), (127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 13), (93, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 14),
(124, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 12), (102, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 13), (125, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 14), (100, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 15),
(120, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 13), (98, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 14), (127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 15), (96, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 16),
(127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 14), (94, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 15), (127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 16), (92, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 17),
(123, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 15), (101, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 16), (124, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 17), (99, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 12),
(127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 16), (97, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 17), (127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 12), (95, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 13),
(126, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 17), (104, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 12), (127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 13), (91, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 14),
(109, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 12), (97, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 15),
(127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 12), (108, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 13), (127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 14), (95, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 15),
(127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 13), (104, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 14), (127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 15), (102, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 16),
(127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 14), (100, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 15), (127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 16), (98, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 17),
(127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 15), (107, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 16), (127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 17), (94, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 12),
(127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 16), (103, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 17), (127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 12), (101, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 13),
(127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 17), (99, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 12), (127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 13), (97, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 14),
(127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 12), (106, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 13), (127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 14), (104, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 15),
(112, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 13), (103, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 16);

-- INTERMUNICIPAL: linhas 9410-22 (12), 8144-22 (1), 607C-10 (2), 9050-22 (13), 9001-22 (14), 9740-22 (15)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 12, 19), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 12, 20),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 12, 21), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 12, 22),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 12, 20), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 12, 21),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 12, 22), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 12, 23),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 12, 21), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 12, 22),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 12, 23), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 12, 18),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 12, 22), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 12, 23),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 12, 18), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 12, 19),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 12, 23), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 12, 18),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 12, 19), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 12, 20),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 12, 18), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 12, 19),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 12, 20), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 12, 21),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 12, 19), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 12, 20),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 12, 21), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 12, 22),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 12, 20), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 12, 23),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 1, 20), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 1, 21),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 1, 22), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 1, 23),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 1, 21), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 1, 22),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 1, 23), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 1, 18),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 1, 22), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 1, 23),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 1, 18), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 1, 19),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 1, 23), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 1, 18),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 1, 19), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 1, 20),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 1, 18), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 1, 19),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 1, 20), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 1, 21),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 1, 19), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 1, 20),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 1, 21), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 1, 22),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 1, 20), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 1, 21),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 1, 22), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 1, 23),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 1, 21), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 1, 18),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 2, 21), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 2, 22),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 2, 23), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 2, 18),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 2, 22), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 2, 23),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 2, 18), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 2, 19),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 2, 23), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 2, 18),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 2, 19), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 2, 20),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 2, 18), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 2, 19),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 2, 20), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 2, 21),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 2, 19), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 2, 20),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 2, 21), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 2, 22),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 2, 20), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 2, 21),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 2, 22), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 2, 23),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 2, 21), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 2, 22),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 2, 23), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 2, 18),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 2, 22), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 2, 19),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 13, 22), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 13, 23),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 13, 18), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 13, 19),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 13, 23), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 13, 18),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 13, 19), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 13, 20),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 13, 18), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 13, 19),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 13, 20), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 13, 21),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 13, 19), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 13, 20),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 13, 21), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 13, 22),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 13, 20), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 13, 21),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 13, 22), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 13, 23),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 13, 21), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 13, 22),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 13, 23), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 13, 18),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 13, 22), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 13, 23),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 13, 18), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 13, 19),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 13, 23), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 13, 20),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 14, 23), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 14, 18),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 14, 19), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 14, 20),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 14, 18), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 14, 19),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 14, 20), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 14, 21),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 14, 19), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 14, 20),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 14, 21), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 14, 22),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 14, 20), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 14, 21),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 14, 22), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 14, 23),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 14, 21), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 14, 22),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 14, 23), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 14, 18),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 14, 22), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 14, 23),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 14, 18), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 14, 19),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 14, 23), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 14, 18),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 14, 19), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 14, 20),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 14, 18), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 14, 21),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 8 HOUR, 15, 18), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 13 HOUR, 15, 19),
(CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 18 HOUR, 15, 20), (CURDATE() - INTERVAL 1 DAY, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 1 DAY + INTERVAL 21 HOUR, 15, 21),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 8 HOUR, 15, 19), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 13 HOUR, 15, 20),
(CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 18 HOUR, 15, 21), (CURDATE() - INTERVAL 2 DAY, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 2 DAY + INTERVAL 21 HOUR, 15, 22),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 8 HOUR, 15, 20), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 13 HOUR, 15, 21),
(CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 18 HOUR, 15, 22), (CURDATE() - INTERVAL 3 DAY, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 3 DAY + INTERVAL 21 HOUR, 15, 23),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 8 HOUR, 15, 21), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 13 HOUR, 15, 22),
(CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 18 HOUR, 15, 23), (CURDATE() - INTERVAL 4 DAY, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 4 DAY + INTERVAL 21 HOUR, 15, 18),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 8 HOUR, 15, 22), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 13 HOUR, 15, 23),
(CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 18 HOUR, 15, 18), (CURDATE() - INTERVAL 5 DAY, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 5 DAY + INTERVAL 21 HOUR, 15, 19),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 8 HOUR, 15, 23), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 13 HOUR, 15, 18),
(CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 18 HOUR, 15, 19), (CURDATE() - INTERVAL 6 DAY, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 6 DAY + INTERVAL 21 HOUR, 15, 20),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 8 HOUR, 15, 18), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 13 HOUR, 15, 19),
(CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 18 HOUR, 15, 20), (CURDATE() - INTERVAL 7 DAY, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, CURDATE() - INTERVAL 7 DAY + INTERVAL 21 HOUR, 15, 21),
(CURDATE() - INTERVAL 8 DAY, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 8 DAY + INTERVAL 8 HOUR, 15, 19), (CURDATE() - INTERVAL 29 DAY, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, CURDATE() - INTERVAL 29 DAY + INTERVAL 8 HOUR, 15, 22);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(35, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 19), (31, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 20), (44, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 21), (32, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 22),
(42, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 20), (27, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 21), (40, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 22), (28, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 23),
(38, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 21), (34, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 22), (36, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 23), (35, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 18),
(45, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 22), (30, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 23), (43, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 18), (31, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 19),
(41, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 23), (37, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 18), (39, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 19), (27, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 20),
(37, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 18), (33, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 19), (46, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 20), (34, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 21),
(44, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 19), (29, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 20), (42, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 21), (30, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 22),
(36, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 20), (45, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 23),
(42, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 20), (36, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 21), (51, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 22), (37, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 23),
(49, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 21), (32, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 22), (47, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 23), (33, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 18),
(45, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 22), (39, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 23), (43, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 18), (40, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 19),
(52, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 23), (35, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 18), (50, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 19), (36, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 20),
(48, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 18), (42, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 19), (46, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 20), (32, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 21),
(44, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 19), (38, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 20), (53, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 21), (39, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 22),
(51, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 20), (34, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 21), (49, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 22), (35, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 23),
(42, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 21), (54, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 18),
(62, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 21), (52, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 22), (60, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 23), (42, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 18),
(58, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 22), (48, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 23), (67, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 18), (49, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 19),
(65, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 23), (44, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 18), (63, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 19), (45, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 20),
(61, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 18), (51, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 19), (59, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 20), (52, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 21),
(57, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 19), (47, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 20), (66, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 21), (48, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 22),
(64, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 20), (43, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 21), (62, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 22), (44, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 23),
(60, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 21), (50, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 22), (58, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 23), (51, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 18),
(60, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 22), (78, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 19),
(122, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 22), (100, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 23), (122, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 18), (88, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 19),
(118, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 23), (96, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 18), (127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 19), (95, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 20),
(125, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 18), (92, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 19), (125, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 20), (91, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 21),
(121, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 19), (99, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 20), (121, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 21), (98, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 22),
(117, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 20), (95, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 21), (127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 22), (94, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 23),
(124, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 21), (91, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 22), (124, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 23), (90, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 18),
(120, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 22), (98, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 23), (120, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 18), (97, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 19),
(114, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 23), (95, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 20),
(127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 23), (100, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 18), (127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 19), (99, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 20),
(127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 18), (107, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 19), (127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 20), (95, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 21),
(127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 19), (103, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 20), (127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 21), (102, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 22),
(127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 20), (99, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 21), (127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 22), (98, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 23),
(127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 21), (106, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 22), (127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 23), (94, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 18),
(126, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 22), (102, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 23), (127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 18), (101, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 19),
(127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 23), (98, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 18), (127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 19), (97, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 20),
(115, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 18), (107, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 21),
(127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 7 HOUR, 18), (109, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 12 HOUR, 19), (127, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 17 HOUR, 20), (107, 0, CURDATE() - INTERVAL 1 DAY + INTERVAL 20 HOUR, 21),
(127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 7 HOUR, 19), (105, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 12 HOUR, 20), (127, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 17 HOUR, 21), (103, 0, CURDATE() - INTERVAL 2 DAY + INTERVAL 20 HOUR, 22),
(127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 7 HOUR, 20), (101, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 12 HOUR, 21), (127, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 17 HOUR, 22), (99, 0, CURDATE() - INTERVAL 3 DAY + INTERVAL 20 HOUR, 23),
(127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 7 HOUR, 21), (108, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 12 HOUR, 22), (127, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 17 HOUR, 23), (106, 0, CURDATE() - INTERVAL 4 DAY + INTERVAL 20 HOUR, 18),
(127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 7 HOUR, 22), (104, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 12 HOUR, 23), (127, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 17 HOUR, 18), (102, 0, CURDATE() - INTERVAL 5 DAY + INTERVAL 20 HOUR, 19),
(127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 7 HOUR, 23), (111, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 12 HOUR, 18), (127, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 17 HOUR, 19), (98, 0, CURDATE() - INTERVAL 6 DAY + INTERVAL 20 HOUR, 20),
(127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 7 HOUR, 18), (107, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 12 HOUR, 19), (127, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 17 HOUR, 20), (105, 0, CURDATE() - INTERVAL 7 DAY + INTERVAL 20 HOUR, 21),
(124, 0, CURDATE() - INTERVAL 8 DAY + INTERVAL 7 HOUR, 19), (112, 0, CURDATE() - INTERVAL 29 DAY + INTERVAL 7 HOUR, 22);

-- MONITORAMENTO: mais 2 ônibus em viagem agora por região (em outro dia, rode de novo estes 2 INSERTs)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE(), NOW() - INTERVAL 40 MINUTE, NULL, 8, 12), (CURDATE(), NOW() - INTERVAL 30 MINUTE, NULL, 10, 13),
(CURDATE(), NOW() - INTERVAL 40 MINUTE, NULL, 13, 18), (CURDATE(), NOW() - INTERVAL 30 MINUTE, NULL, 14, 19);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(40, 0, NOW() - INTERVAL 20 MINUTE, 12), (73, 0, NOW() - INTERVAL 10 MINUTE, 13),
(85, 0, NOW() - INTERVAL 20 MINUTE, 18), (103, 0, NOW() - INTERVAL 10 MINUTE, 19);

-- MONITORAMENTO: linhas que não tinham ônibus em viagem (3301-10, 4310-10, 9410-22 e 9740-22)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus) VALUES
(CURDATE(), NOW() - INTERVAL 40 MINUTE, NULL, 11, 14), (CURDATE(), NOW() - INTERVAL 30 MINUTE, NULL, 9, 15),
(CURDATE(), NOW() - INTERVAL 40 MINUTE, NULL, 12, 20), (CURDATE(), NOW() - INTERVAL 30 MINUTE, NULL, 15, 21);

INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor) VALUES
(112, 0, NOW() - INTERVAL 20 MINUTE, 14), (45, 0, NOW() - INTERVAL 10 MINUTE, 15),
(36, 0, NOW() - INTERVAL 20 MINUTE, 20), (115, 0, NOW() - INTERVAL 10 MINUTE, 21);

-- PADRÃO SEMANAL da linha 5106-10 (id 7): sábado sem "alta" (fica em atenção alta); domingo: 40% (06h-09h),
-- 72% (09h-16h), 85% (16h-19h) e 20% (19h-23h).
-- Usa o dia da semana (1 = domingo, 7 = sábado), então vale em qualquer data em que o script for rodado.
-- O id_registro > 0 é só para o modo seguro do Workbench aceitar o UPDATE.

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 103
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 7 AND HOUR(viagem.dt_hora_inicio) = 7
  AND registro_sensor.id_registro > 0; -- sábado, 7h

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 104
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 7 AND HOUR(viagem.dt_hora_inicio) = 17
  AND registro_sensor.id_registro > 0; -- sábado, 17h

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 40
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 1 AND HOUR(viagem.dt_hora_inicio) = 7
  AND registro_sensor.id_registro > 0; -- domingo, 7h

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 72
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 1 AND HOUR(viagem.dt_hora_inicio) = 12
  AND registro_sensor.id_registro > 0; -- domingo, 12h

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 85
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 1 AND HOUR(viagem.dt_hora_inicio) = 17
  AND registro_sensor.id_registro > 0; -- domingo, 17h

UPDATE registro_sensor
JOIN sensor ON sensor.id_sensor = registro_sensor.fk_sensor
JOIN viagem ON viagem.fk_onibus = sensor.fk_onibus AND viagem.dt_hora_inicio = registro_sensor.data_hora
SET registro_sensor.movimento_entrada = 20
WHERE viagem.fk_linha = 7 AND DAYOFWEEK(viagem.dt_viagem) = 1 AND HOUR(viagem.dt_hora_inicio) = 20
  AND registro_sensor.id_registro > 0; -- domingo, 20h
