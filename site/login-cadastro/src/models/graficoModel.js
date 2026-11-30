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

module.exports = {
    buscarRemanejamento,
    buscarMonitoramento
}
