var database = require("../database/config");

// Gráfico 1: linhas de origem e destino do remanejamento (a junção origem → destino é feita no JS da dashboard)
// O filtro periodo = 'atual' fica no JS: pelo Node, comparar o periodo da VIEW com um texto dá erro de collation
function buscarRemanejamento(idEmpresa) {

    var instrucaoSql = `SELECT
                        periodo,
                        linha,
                        papel,
                        ocupacao,
                        ocupacao_menos_1,
                        ocupacao_mais_1
                    FROM vw_kpi_remanejamento
                    WHERE fk_empresa = ${idEmpresa}
                    ORDER BY ocupacao`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// Gráfico 2: situação atual de cada ônibus em viagem (a classificação e o status do sensor são calculados no JS)
function buscarMonitoramento(idEmpresa) {

    var instrucaoSql = `SELECT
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
                    WHERE onibus.fk_empresa = ${idEmpresa}
                      AND viagem.dt_viagem = CURDATE()
                      AND viagem.dt_hora_fim IS NULL
                      AND registro_sensor.data_hora >= viagem.dt_hora_inicio
                    GROUP BY onibus.placa, linha.codigo, onibus.capacidade_maxima
                    ORDER BY onibus.placa`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// Gráfico 3: uma linha por viagem da linha escolhida nas últimas 4 semanas
// (a separação por dia da semana e faixa de horário é feita no JS da dashboard)
function buscarPadraoSemanal(idEmpresa, idLinha) {

    var instrucaoSql = `SELECT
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
                    WHERE linha.fk_empresa = ${idEmpresa}
                      AND linha.id_linha = ${idLinha}
                      AND viagem.dt_viagem BETWEEN CURDATE() - INTERVAL 28 DAY AND CURDATE() - INTERVAL 1 DAY
                    GROUP BY viagem.id_viagem, viagem.dt_viagem, viagem.dt_hora_inicio, onibus.capacidade_maxima
                    ORDER BY viagem.dt_hora_inicio`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// Gráfico 3: linhas da empresa para o seletor de linha
function buscarLinhas(idEmpresa) {

    var instrucaoSql = `SELECT id_linha, codigo, regiao
                    FROM linha
                    WHERE fk_empresa = ${idEmpresa}
                    ORDER BY codigo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

module.exports = {
    buscarRemanejamento,
    buscarMonitoramento,
    buscarPadraoSemanal,
    buscarLinhas
}
