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
    CONSTRAINT ch_tipo_perfil CHECK (tipo_perfil IN ('Administrador', 'Operador')),
    CONSTRAINT fk_usuario_empresa FOREIGN KEY (fk_empresa)
        REFERENCES empresa(id_empresa),
    CONSTRAINT fk_usuario_adm FOREIGN KEY (fk_adm)
        REFERENCES usuario(id_usuario)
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



-- =====================================================================================
-- ====== DADOS DE DEMONSTRAÇÃO DA DASHBOARD (empresa 1 - Mobi Brasil) ====== --
-- Só INSERTs. Rodar UMA vez, depois do resto do script (as linhas novas têm código único,
-- então rodar de novo dá erro de duplicidade na primeira instrução).
--
-- O que preenche:
-- - KPIs, oportunidades de remanejamento e padrão semanal: 8 semanas de viagens finalizadas
--   (4 semanas do período atual + 4 do período anterior), 4 viagens por dia em cada linha
--   (07h, 12h, 17h e 20h), com ocupação que muda conforme o horário e o dia da semana.
-- - Monitoramento atual: uma viagem em andamento HOJE para cada um dos 8 ônibus da simulação
--   do sensor (4 municipais e 4 intermunicipais). As datas usam CURDATE(), então em outro dia
--   é preciso rodar de novo só as duas últimas instruções (viagens de hoje e seus registros).
--
-- Ocupação média planejada de cada linha no período atual (28 dias):
--   MUNICIPAL                                  INTERMUNICIPAL
--   4310-10  ~44%  baixa  (origem prioritária) 8144-22  ~41%  baixa  (origem prioritária)
--   6200-10  ~59%  baixa  (origem a avaliar)   9120-22  ~61%  baixa  (origem a avaliar)
--   2290-10  ~85%  adequada                    607C-10  ~72%  atenção baixa
--   5106-10  ~94%  adequada                    9300-22  ~91%  adequada
--   8700-10  ~108% alta   (destino)            9050-22  ~108% alta   (destino)
--   3301-10  ~114% alta   (destino)            9001-22  ~116% alta   (destino)
-- O remanejamento sempre junta linhas da MESMA região, então cada filtro mostra 2 oportunidades.
-- =====================================================================================

-- 1) Linhas novas: 4 municipais e 4 intermunicipais
INSERT INTO linha (codigo, nome, total_passageiros, regiao, fk_empresa) VALUES
('4310-10', 'Vila Mariana - Lapa', 0, 'Municipal', 1),
('6200-10', 'Santana - Butantã', 0, 'Municipal', 1),
('2290-10', 'Penha - Sé', 0, 'Municipal', 1),
('3301-10', 'Itaquera - Brás', 0, 'Municipal', 1),
('9001-22', 'Guarulhos - Tietê', 0, 'Intermunicipal', 1),
('9050-22', 'Osasco - Barra Funda', 0, 'Intermunicipal', 1),
('9120-22', 'São Bernardo - Jabaquara', 0, 'Intermunicipal', 1),
('9300-22', 'Santo André - Tamanduateí', 0, 'Intermunicipal', 1);

-- 2) Ônibus do histórico (placas começando com DB), capacidade 100
--    2 por linha; as linhas 6200-10 e 9120-22 têm 3, porque com 2 ônibus e ~60% de ocupação
--    tirar um ônibus deixaria a linha acima de 100% e ela não seria candidata a origem
INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('DBM1A01', 100, 'Ativo', 1), ('DBM1A02', 100, 'Ativo', 1),                                -- 4310-10
('DBM2B01', 100, 'Ativo', 1), ('DBM2B02', 100, 'Ativo', 1), ('DBM2B03', 100, 'Ativo', 1),  -- 6200-10
('DBM3C01', 100, 'Ativo', 1), ('DBM3C02', 100, 'Ativo', 1),                                -- 2290-10
('DBM4D01', 100, 'Ativo', 1), ('DBM4D02', 100, 'Ativo', 1),                                -- 3301-10
('DBM5E01', 100, 'Ativo', 1), ('DBM5E02', 100, 'Ativo', 1),                                -- 8700-10
('DBM6F01', 100, 'Ativo', 1), ('DBM6F02', 100, 'Ativo', 1),                                -- 5106-10
('DBI1A01', 100, 'Ativo', 1), ('DBI1A02', 100, 'Ativo', 1),                                -- 8144-22
('DBI2B01', 100, 'Ativo', 1), ('DBI2B02', 100, 'Ativo', 1),                                -- 607C-10
('DBI3C01', 100, 'Ativo', 1), ('DBI3C02', 100, 'Ativo', 1),                                -- 9001-22
('DBI4D01', 100, 'Ativo', 1), ('DBI4D02', 100, 'Ativo', 1),                                -- 9050-22
('DBI5E01', 100, 'Ativo', 1), ('DBI5E02', 100, 'Ativo', 1), ('DBI5E03', 100, 'Ativo', 1),  -- 9120-22
('DBI6F01', 100, 'Ativo', 1), ('DBI6F02', 100, 'Ativo', 1);                                -- 9300-22

-- 3) Um sensor para cada ônibus novo
INSERT INTO sensor (modelo, data_instalacao, status_sensor, fk_onibus)
SELECT 'HC-SR04', CURDATE() - INTERVAL 60 DAY, 'Ativo', id_onibus
FROM onibus
WHERE placa LIKE 'DB%';

-- 4) Viagens finalizadas dos últimos 56 dias: 4 por dia em cada linha (07h, 12h, 17h e 20h, 50 min cada)
--    Os ônibus da linha se revezam a cada viagem, então o mesmo ônibus nunca tem duas viagens ao mesmo tempo
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus)
WITH RECURSIVE dias (dia) AS (
    SELECT 1
    UNION ALL
    SELECT dia + 1 FROM dias WHERE dia < 56
)
SELECT
    CURDATE() - INTERVAL dias.dia DAY,
    CURDATE() - INTERVAL dias.dia DAY + INTERVAL horarios.hora HOUR,
    CURDATE() - INTERVAL dias.dia DAY + INTERVAL horarios.hora HOUR + INTERVAL 50 MINUTE,
    linha.id_linha,
    onibus.id_onibus
FROM dias
CROSS JOIN (
    SELECT 0 AS indice, 7 AS hora UNION ALL
    SELECT 1, 12 UNION ALL
    SELECT 2, 17 UNION ALL
    SELECT 3, 20
) AS horarios
CROSS JOIN (
    SELECT '4310-10' AS codigo, 2 AS qtd_onibus, 'DBM1A01' AS onibus_1, 'DBM1A02' AS onibus_2, NULL AS onibus_3 UNION ALL
    SELECT '6200-10', 3, 'DBM2B01', 'DBM2B02', 'DBM2B03' UNION ALL
    SELECT '2290-10', 2, 'DBM3C01', 'DBM3C02', NULL UNION ALL
    SELECT '3301-10', 2, 'DBM4D01', 'DBM4D02', NULL UNION ALL
    SELECT '8700-10', 2, 'DBM5E01', 'DBM5E02', NULL UNION ALL
    SELECT '5106-10', 2, 'DBM6F01', 'DBM6F02', NULL UNION ALL
    SELECT '8144-22', 2, 'DBI1A01', 'DBI1A02', NULL UNION ALL
    SELECT '607C-10', 2, 'DBI2B01', 'DBI2B02', NULL UNION ALL
    SELECT '9001-22', 2, 'DBI3C01', 'DBI3C02', NULL UNION ALL
    SELECT '9050-22', 2, 'DBI4D01', 'DBI4D02', NULL UNION ALL
    SELECT '9120-22', 3, 'DBI5E01', 'DBI5E02', 'DBI5E03' UNION ALL
    SELECT '9300-22', 2, 'DBI6F01', 'DBI6F02', NULL
) AS frota
JOIN linha ON linha.codigo = frota.codigo AND linha.fk_empresa = 1
JOIN onibus ON onibus.placa = CASE MOD(dias.dia + horarios.indice, frota.qtd_onibus)
                                  WHEN 0 THEN frota.onibus_1
                                  WHEN 1 THEN frota.onibus_2
                                  ELSE frota.onibus_3
                              END;

-- 5) Registros do sensor das viagens finalizadas: 2 registros de entrada por viagem (10 e 20 min depois
--    da saída), somando os passageiros da viagem (em 2 partes porque movimento_entrada é TINYINT, máx. 127)
--    passageiros = ocupação base da linha × fator do horário × fator do dia da semana ± variação de até 5
--      horário: 07h ×1,15 · 12h ×0,85 · 17h ×1,20 · 20h ×0,80 (pico de manhã e no fim da tarde)
--      dia:     segunda a sexta ×1,06 · sábado ×0,85 · domingo ×0,75
--    ocupacao_atual vale para os últimos 28 dias e ocupacao_anterior para os 28 dias antes (comparativos das KPIs)
INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor)
WITH passageiros_viagem AS (
    SELECT
        viagem.dt_hora_inicio AS inicio,
        sensor.id_sensor,
        ROUND(
            CASE
                WHEN viagem.dt_viagem >= CURDATE() - INTERVAL 28 DAY THEN ocupacoes.ocupacao_atual
                ELSE ocupacoes.ocupacao_anterior
            END
            * CASE HOUR(viagem.dt_hora_inicio) WHEN 7 THEN 1.15 WHEN 12 THEN 0.85 WHEN 17 THEN 1.20 ELSE 0.80 END
            * CASE WEEKDAY(viagem.dt_viagem) WHEN 5 THEN 0.85 WHEN 6 THEN 0.75 ELSE 1.06 END
            + MOD(DATEDIFF(CURDATE(), viagem.dt_viagem) * 7 + HOUR(viagem.dt_hora_inicio) * 3 + linha.id_linha * 5, 11) - 5
        ) AS passageiros
    FROM viagem
    JOIN linha ON linha.id_linha = viagem.fk_linha
    JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
    JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
    JOIN (
        SELECT '4310-10' AS codigo, 45 AS ocupacao_atual, 58 AS ocupacao_anterior UNION ALL
        SELECT '6200-10', 60, 66 UNION ALL
        SELECT '2290-10', 86, 74 UNION ALL
        SELECT '3301-10', 116, 104 UNION ALL
        SELECT '8700-10', 110, 112 UNION ALL
        SELECT '5106-10', 95, 108 UNION ALL
        SELECT '8144-22', 42, 50 UNION ALL
        SELECT '607C-10', 73, 68 UNION ALL
        SELECT '9001-22', 118, 110 UNION ALL
        SELECT '9050-22', 110, 96 UNION ALL
        SELECT '9120-22', 62, 80 UNION ALL
        SELECT '9300-22', 92, 90
    ) AS ocupacoes ON ocupacoes.codigo = linha.codigo
    WHERE onibus.placa LIKE 'DB%'
)
SELECT CEIL(passageiros / 2), 0, inicio + INTERVAL 10 MINUTE, id_sensor FROM passageiros_viagem
UNION ALL
SELECT FLOOR(passageiros / 2), 0, inicio + INTERVAL 20 MINUTE, id_sensor FROM passageiros_viagem;

-- 6) Viagens em andamento HOJE dos 8 ônibus da simulação do sensor (aparecem no Monitoramento atual)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus)
SELECT CURDATE(), NOW() - INTERVAL 40 MINUTE, NULL, linha.id_linha, onibus.id_onibus
FROM (
    SELECT 'QRS9E10' AS placa, '5106-10' AS codigo UNION ALL   -- municipal
    SELECT 'GHK7C21', '8700-10' UNION ALL                      -- municipal
    SELECT 'FRT2B45', '8700-10' UNION ALL                      -- municipal
    SELECT 'MNP3D88', '5106-10' UNION ALL                      -- municipal
    SELECT 'LEO6671', '607C-10' UNION ALL                      -- intermunicipal
    SELECT 'JCC3412', '607C-10' UNION ALL                      -- intermunicipal
    SELECT 'ABC1134', '8144-22' UNION ALL                      -- intermunicipal
    SELECT 'CBA1234', '8144-22'                                -- intermunicipal
) AS em_andamento
JOIN linha ON linha.codigo = em_andamento.codigo AND linha.fk_empresa = 1
JOIN onibus ON onibus.placa = em_andamento.placa;

-- 7) Passageiros a bordo agora em cada um desses ônibus, um de cada faixa (mesmos cenários do main.js):
--    entrada inicial há 30 min + um embarque e um desembarque de 3 pessoas há 5 min
INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor)
SELECT movimentos.entradas, movimentos.saidas, NOW() - INTERVAL movimentos.minutos_atras MINUTE, sensor.id_sensor
FROM (
    SELECT 'QRS9E10' AS placa, 50 AS entradas, 0 AS saidas, 30 AS minutos_atras UNION ALL  -- baixa (50%)
    SELECT 'GHK7C21', 85, 0, 30 UNION ALL   -- adequada (85%)
    SELECT 'FRT2B45', 103, 0, 30 UNION ALL  -- atenção alta (103%)
    SELECT 'MNP3D88', 112, 0, 30 UNION ALL  -- alta (112%)
    SELECT 'LEO6671', 40, 0, 30 UNION ALL   -- baixa (40%)
    SELECT 'JCC3412', 72, 0, 30 UNION ALL   -- atenção baixa (72%)
    SELECT 'ABC1134', 88, 0, 30 UNION ALL   -- adequada (88%)
    SELECT 'CBA1234', 115, 0, 30            -- alta (115%)
    UNION ALL
    SELECT placa, 3, 0, 5 FROM (SELECT 'QRS9E10' AS placa UNION ALL SELECT 'GHK7C21' UNION ALL SELECT 'FRT2B45'
        UNION ALL SELECT 'MNP3D88' UNION ALL SELECT 'LEO6671' UNION ALL SELECT 'JCC3412'
        UNION ALL SELECT 'ABC1134' UNION ALL SELECT 'CBA1234') AS embarque
    UNION ALL
    SELECT placa, 0, 3, 5 FROM (SELECT 'QRS9E10' AS placa UNION ALL SELECT 'GHK7C21' UNION ALL SELECT 'FRT2B45'
        UNION ALL SELECT 'MNP3D88' UNION ALL SELECT 'LEO6671' UNION ALL SELECT 'JCC3412'
        UNION ALL SELECT 'ABC1134' UNION ALL SELECT 'CBA1234') AS desembarque
) AS movimentos
JOIN onibus ON onibus.placa = movimentos.placa
JOIN sensor ON sensor.fk_onibus = onibus.id_onibus;


-- =====================================================================================
-- ====== MAIS DADOS DE DEMONSTRAÇÃO: OPORTUNIDADES E MONITORAMENTO (empresa 1) ====== --
-- Só INSERTs. Rodar UMA vez, depois da seção "DADOS DE DEMONSTRAÇÃO DA DASHBOARD".
--
-- O que acrescenta:
-- - 12 linhas novas (6 municipais e 6 intermunicipais): 3 vazias e 3 lotadas em cada região,
--   com 8 semanas de histórico. Com elas, a tabela de oportunidades passa de 2 para 5 em cada filtro.
-- - 12 ônibus a mais no Monitoramento atual (6 municipais e 6 intermunicipais), com viagem em
--   andamento HOJE. Como usam CURDATE(), em outro dia é preciso rodar de novo só as duas últimas
--   instruções desta seção (e as duas últimas da seção anterior).
--
-- Ocupação média planejada das linhas novas no período atual (28 dias):
--   MUNICIPAL                                     INTERMUNICIPAL
--   1180-10  ~37%  baixa (origem prioritária)     9410-22  ~35%  baixa (origem prioritária)
--   7012-10  ~47%  baixa (origem prioritária)     9630-22  ~46%  baixa (origem prioritária)
--   5520-10  ~51%  baixa (origem a avaliar)       9520-22  ~54%  baixa (origem a avaliar)
--   6450-10  ~108% alta  (destino)                9960-22  ~108% alta  (destino)
--   8020-10  ~110% alta  (destino)                9850-22  ~111% alta  (destino)
--   2777-10  ~118% alta  (destino)                9740-22  ~119% alta  (destino)
-- Pares de remanejamento resultantes (sempre na mesma região):
--   Municipal:      1180-10 → 2777-10 · 4310-10 → 3301-10 · 7012-10 → 8020-10 · 5520-10 → 6450-10 · 6200-10 → 8700-10
--   Intermunicipal: 9410-22 → 9740-22 · 8144-22 → 9001-22 · 9630-22 → 9850-22 · 9520-22 → 9960-22 · 9120-22 → 9050-22
-- =====================================================================================

-- 1) Linhas novas: 3 vazias e 3 lotadas em cada região
INSERT INTO linha (codigo, nome, total_passageiros, regiao, fk_empresa) VALUES
('1180-10', 'Jardim Ângela - Santo Amaro', 0, 'Municipal', 1),
('7012-10', 'Cidade Tiradentes - Sé', 0, 'Municipal', 1),
('5520-10', 'Pirituba - Lapa', 0, 'Municipal', 1),
('6450-10', 'Brasilândia - Centro', 0, 'Municipal', 1),
('8020-10', 'Grajaú - Paulista', 0, 'Municipal', 1),
('2777-10', 'Capão Redondo - Pinheiros', 0, 'Municipal', 1),
('9410-22', 'Mauá - Ipiranga', 0, 'Intermunicipal', 1),
('9630-22', 'Embu das Artes - Capão Redondo', 0, 'Intermunicipal', 1),
('9520-22', 'Cotia - Butantã', 0, 'Intermunicipal', 1),
('9960-22', 'Diadema - Jabaquara', 0, 'Intermunicipal', 1),
('9850-22', 'Taboão da Serra - Pinheiros', 0, 'Intermunicipal', 1),
('9740-22', 'Barueri - Barra Funda', 0, 'Intermunicipal', 1);

-- 2) Ônibus das linhas novas (placas DB...), capacidade 100
--    as linhas 5520-10 e 9520-22 têm 3 ônibus: com ~50% de ocupação e só 2 ônibus, tirar um deixaria
--    a linha acima de 100% e ela não seria candidata a origem
INSERT INTO onibus (placa, capacidade_maxima, status_onibus, fk_empresa) VALUES
('DBM7G01', 100, 'Ativo', 1), ('DBM7G02', 100, 'Ativo', 1),                                -- 1180-10
('DBM8H01', 100, 'Ativo', 1), ('DBM8H02', 100, 'Ativo', 1),                                -- 7012-10
('DBM9J01', 100, 'Ativo', 1), ('DBM9J02', 100, 'Ativo', 1), ('DBM9J03', 100, 'Ativo', 1),  -- 5520-10
('DBMAK01', 100, 'Ativo', 1), ('DBMAK02', 100, 'Ativo', 1),                                -- 6450-10
('DBMBL01', 100, 'Ativo', 1), ('DBMBL02', 100, 'Ativo', 1),                                -- 8020-10
('DBMCM01', 100, 'Ativo', 1), ('DBMCM02', 100, 'Ativo', 1),                                -- 2777-10
('DBI7G01', 100, 'Ativo', 1), ('DBI7G02', 100, 'Ativo', 1),                                -- 9410-22
('DBI8H01', 100, 'Ativo', 1), ('DBI8H02', 100, 'Ativo', 1),                                -- 9630-22
('DBI9J01', 100, 'Ativo', 1), ('DBI9J02', 100, 'Ativo', 1), ('DBI9J03', 100, 'Ativo', 1),  -- 9520-22
('DBIAK01', 100, 'Ativo', 1), ('DBIAK02', 100, 'Ativo', 1),                                -- 9960-22
('DBIBL01', 100, 'Ativo', 1), ('DBIBL02', 100, 'Ativo', 1),                                -- 9850-22
('DBICM01', 100, 'Ativo', 1), ('DBICM02', 100, 'Ativo', 1);                                -- 9740-22

-- 3) Um sensor para cada ônibus novo (só os que ainda não têm sensor)
INSERT INTO sensor (modelo, data_instalacao, status_sensor, fk_onibus)
SELECT 'HC-SR04', CURDATE() - INTERVAL 60 DAY, 'Ativo', id_onibus
FROM onibus
WHERE placa LIKE 'DB%'
  AND id_onibus NOT IN (SELECT fk_onibus FROM sensor);

-- 4) Viagens finalizadas dos últimos 56 dias das linhas novas (mesma regra da seção anterior:
--    4 por dia, às 07h, 12h, 17h e 20h, com os ônibus da linha se revezando)
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus)
WITH RECURSIVE dias (dia) AS (
    SELECT 1
    UNION ALL
    SELECT dia + 1 FROM dias WHERE dia < 56
)
SELECT
    CURDATE() - INTERVAL dias.dia DAY,
    CURDATE() - INTERVAL dias.dia DAY + INTERVAL horarios.hora HOUR,
    CURDATE() - INTERVAL dias.dia DAY + INTERVAL horarios.hora HOUR + INTERVAL 50 MINUTE,
    linha.id_linha,
    onibus.id_onibus
FROM dias
CROSS JOIN (
    SELECT 0 AS indice, 7 AS hora UNION ALL
    SELECT 1, 12 UNION ALL
    SELECT 2, 17 UNION ALL
    SELECT 3, 20
) AS horarios
CROSS JOIN (
    SELECT '1180-10' AS codigo, 2 AS qtd_onibus, 'DBM7G01' AS onibus_1, 'DBM7G02' AS onibus_2, NULL AS onibus_3 UNION ALL
    SELECT '7012-10', 2, 'DBM8H01', 'DBM8H02', NULL UNION ALL
    SELECT '5520-10', 3, 'DBM9J01', 'DBM9J02', 'DBM9J03' UNION ALL
    SELECT '6450-10', 2, 'DBMAK01', 'DBMAK02', NULL UNION ALL
    SELECT '8020-10', 2, 'DBMBL01', 'DBMBL02', NULL UNION ALL
    SELECT '2777-10', 2, 'DBMCM01', 'DBMCM02', NULL UNION ALL
    SELECT '9410-22', 2, 'DBI7G01', 'DBI7G02', NULL UNION ALL
    SELECT '9630-22', 2, 'DBI8H01', 'DBI8H02', NULL UNION ALL
    SELECT '9520-22', 3, 'DBI9J01', 'DBI9J02', 'DBI9J03' UNION ALL
    SELECT '9960-22', 2, 'DBIAK01', 'DBIAK02', NULL UNION ALL
    SELECT '9850-22', 2, 'DBIBL01', 'DBIBL02', NULL UNION ALL
    SELECT '9740-22', 2, 'DBICM01', 'DBICM02', NULL
) AS frota
JOIN linha ON linha.codigo = frota.codigo AND linha.fk_empresa = 1
JOIN onibus ON onibus.placa = CASE MOD(dias.dia + horarios.indice, frota.qtd_onibus)
                                  WHEN 0 THEN frota.onibus_1
                                  WHEN 1 THEN frota.onibus_2
                                  ELSE frota.onibus_3
                              END;

-- 5) Registros do sensor dessas viagens (mesma fórmula da seção anterior:
--    ocupação base × fator do horário × fator do dia da semana ± variação de até 5, em 2 registros de entrada)
INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor)
WITH passageiros_viagem AS (
    SELECT
        viagem.dt_hora_inicio AS inicio,
        sensor.id_sensor,
        ROUND(
            CASE
                WHEN viagem.dt_viagem >= CURDATE() - INTERVAL 28 DAY THEN ocupacoes.ocupacao_atual
                ELSE ocupacoes.ocupacao_anterior
            END
            * CASE HOUR(viagem.dt_hora_inicio) WHEN 7 THEN 1.15 WHEN 12 THEN 0.85 WHEN 17 THEN 1.20 ELSE 0.80 END
            * CASE WEEKDAY(viagem.dt_viagem) WHEN 5 THEN 0.85 WHEN 6 THEN 0.75 ELSE 1.06 END
            + MOD(DATEDIFF(CURDATE(), viagem.dt_viagem) * 7 + HOUR(viagem.dt_hora_inicio) * 3 + linha.id_linha * 5, 11) - 5
        ) AS passageiros
    FROM viagem
    JOIN linha ON linha.id_linha = viagem.fk_linha
    JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
    JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
    JOIN (
        SELECT '1180-10' AS codigo, 38 AS ocupacao_atual, 46 AS ocupacao_anterior UNION ALL
        SELECT '7012-10', 48, 55 UNION ALL
        SELECT '5520-10', 52, 61 UNION ALL
        SELECT '6450-10', 110, 99 UNION ALL
        SELECT '8020-10', 112, 107 UNION ALL
        SELECT '2777-10', 120, 113 UNION ALL
        SELECT '9410-22', 36, 41 UNION ALL
        SELECT '9630-22', 47, 52 UNION ALL
        SELECT '9520-22', 55, 64 UNION ALL
        SELECT '9960-22', 110, 101 UNION ALL
        SELECT '9850-22', 113, 106 UNION ALL
        SELECT '9740-22', 121, 115
    ) AS ocupacoes ON ocupacoes.codigo = linha.codigo
)
SELECT CEIL(passageiros / 2), 0, inicio + INTERVAL 10 MINUTE, id_sensor FROM passageiros_viagem
UNION ALL
SELECT FLOOR(passageiros / 2), 0, inicio + INTERVAL 20 MINUTE, id_sensor FROM passageiros_viagem;

-- 6) Viagens em andamento HOJE de mais 12 ônibus (6 municipais e 6 intermunicipais), cada um na sua linha
INSERT INTO viagem (dt_viagem, dt_hora_inicio, dt_hora_fim, fk_linha, fk_onibus)
SELECT CURDATE(), NOW() - INTERVAL em_andamento.minutos_atras MINUTE, NULL, linha.id_linha, onibus.id_onibus
FROM (
    SELECT 'DBM7G01' AS placa, '1180-10' AS codigo, 55 AS minutos_atras UNION ALL  -- municipal
    SELECT 'DBM3C01', '2290-10', 50 UNION ALL                                      -- municipal
    SELECT 'DBM9J01', '5520-10', 45 UNION ALL                                      -- municipal
    SELECT 'DBMCM01', '2777-10', 40 UNION ALL                                      -- municipal
    SELECT 'DBM6F01', '5106-10', 35 UNION ALL                                      -- municipal
    SELECT 'DBMBL01', '8020-10', 30 UNION ALL                                      -- municipal
    SELECT 'DBI7G01', '9410-22', 55 UNION ALL                                      -- intermunicipal
    SELECT 'DBI2B01', '607C-10', 50 UNION ALL                                      -- intermunicipal
    SELECT 'DBI9J01', '9520-22', 45 UNION ALL                                      -- intermunicipal
    SELECT 'DBICM01', '9740-22', 40 UNION ALL                                      -- intermunicipal
    SELECT 'DBI6F01', '9300-22', 35 UNION ALL                                      -- intermunicipal
    SELECT 'DBI4D01', '9050-22', 30                                                -- intermunicipal
) AS em_andamento
JOIN linha ON linha.codigo = em_andamento.codigo AND linha.fk_empresa = 1
JOIN onibus ON onibus.placa = em_andamento.placa;

-- 7) Passageiros a bordo agora nesses 12 ônibus (todas as faixas aparecem nos dois tipos de linha):
--    entrada inicial 20 min atrás + um embarque e um desembarque de 2 pessoas 3 min atrás
INSERT INTO registro_sensor (movimento_entrada, movimento_saida, data_hora, fk_sensor)
SELECT movimentos.entradas, movimentos.saidas, NOW() - INTERVAL movimentos.minutos_atras MINUTE, sensor.id_sensor
FROM (
    SELECT 'DBM7G01' AS placa, 36 AS entradas, 0 AS saidas, 20 AS minutos_atras UNION ALL  -- baixa (36%)
    SELECT 'DBM3C01', 74, 0, 20 UNION ALL   -- atenção baixa (74%)
    SELECT 'DBM9J01', 58, 0, 20 UNION ALL   -- baixa (58%)
    SELECT 'DBMCM01', 121, 0, 20 UNION ALL  -- alta (121%)
    SELECT 'DBM6F01', 92, 0, 20 UNION ALL   -- adequada (92%)
    SELECT 'DBMBL01', 104, 0, 20 UNION ALL  -- atenção alta (104%)
    SELECT 'DBI7G01', 33, 0, 20 UNION ALL   -- baixa (33%)
    SELECT 'DBI2B01', 71, 0, 20 UNION ALL   -- atenção baixa (71%)
    SELECT 'DBI9J01', 62, 0, 20 UNION ALL   -- baixa (62%)
    SELECT 'DBICM01', 118, 0, 20 UNION ALL  -- alta (118%)
    SELECT 'DBI6F01', 81, 0, 20 UNION ALL   -- adequada (81%)
    SELECT 'DBI4D01', 102, 0, 20            -- atenção alta (102%)
    UNION ALL
    SELECT placa, 2, 0, 3 FROM (SELECT 'DBM7G01' AS placa UNION ALL SELECT 'DBM3C01' UNION ALL SELECT 'DBM9J01'
        UNION ALL SELECT 'DBMCM01' UNION ALL SELECT 'DBM6F01' UNION ALL SELECT 'DBMBL01'
        UNION ALL SELECT 'DBI7G01' UNION ALL SELECT 'DBI2B01' UNION ALL SELECT 'DBI9J01'
        UNION ALL SELECT 'DBICM01' UNION ALL SELECT 'DBI6F01' UNION ALL SELECT 'DBI4D01') AS embarque
    UNION ALL
    SELECT placa, 0, 2, 3 FROM (SELECT 'DBM7G01' AS placa UNION ALL SELECT 'DBM3C01' UNION ALL SELECT 'DBM9J01'
        UNION ALL SELECT 'DBMCM01' UNION ALL SELECT 'DBM6F01' UNION ALL SELECT 'DBMBL01'
        UNION ALL SELECT 'DBI7G01' UNION ALL SELECT 'DBI2B01' UNION ALL SELECT 'DBI9J01'
        UNION ALL SELECT 'DBICM01' UNION ALL SELECT 'DBI6F01' UNION ALL SELECT 'DBI4D01') AS desembarque
) AS movimentos
JOIN onibus ON onibus.placa = movimentos.placa
JOIN sensor ON sensor.fk_onibus = onibus.id_onibus;
