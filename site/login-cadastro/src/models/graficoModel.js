var database = require("../database/config");
var ocupacaoSql = require("./ocupacaoSql");

// Gráfico 1: linhas de origem e destino do remanejamento (a junção origem → destino é feita no JS da dashboard)
// Mesma regra da vw_kpi_remanejamento, mas com o período (7 ou 28 dias) e o tipo de linha escolhidos no filtro.
// [ALTERADO] o tipo de linha (regiao) agora entra no SQL: só é possível remanejar um ônibus entre linhas
// da MESMA região (municipal → municipal, intermunicipal → intermunicipal). Antes vinham todas as linhas
// da empresa e a dashboard podia juntar uma origem intermunicipal com um destino municipal.
// A linha específica continua NÃO entrando aqui: a dashboard monta os pares com todas as linhas da região
// e depois mostra só os pares em que a linha escolhida aparece, como origem ou destino
// O filtro periodo = 'atual' fica no JS: pelo Node, comparar o periodo com um texto pode dar erro de collation
function buscarRemanejamento(idEmpresa, filtros) {

    // [ALTERADO] antes era só { dias }: agora vai também a regiao
    var filtrosPeriodoERegiao = {
        dias: filtros.dias,
        regiao: filtros.regiao
    };

    var instrucaoSql = `SELECT
                        periodo,
                        id_linha,
                        regiao,
                        linha,
                        ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) AS ocupacao,
                        ROUND(SUM(passageiros) / SUM(capacidade) * 100 * COUNT(DISTINCT id_onibus) / (COUNT(DISTINCT id_onibus) - 1), 1) AS ocupacao_menos_1,
                        ROUND(SUM(passageiros) / SUM(capacidade) * 100 * COUNT(DISTINCT id_onibus) / (COUNT(DISTINCT id_onibus) + 1), 1) AS ocupacao_mais_1,
                        CASE WHEN SUM(passageiros) / SUM(capacidade) * 100 > 105 THEN 'Destino' ELSE 'Origem' END AS papel
                    FROM (${ocupacaoSql.montarOcupacaoViagem(idEmpresa, filtrosPeriodoERegiao)}) AS ocupacao_viagem
                    GROUP BY periodo, id_linha, regiao, linha
                    HAVING ocupacao > 105 OR (ocupacao < 70 AND ocupacao_menos_1 <= 100)
                    ORDER BY ocupacao`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// Gráfico 2: situação atual de cada ônibus em viagem (a classificação da ocupação é calculada no JS)
// O id_linha e a regiao vão junto para a dashboard filtrar pelo tipo de linha e pela linha escolhidos
// [ALTERADO] o status do sensor vem da coluna sensor.status_sensor (Ativo, Manutencao ou Desativado);
// antes era calculado no JS pelo tempo desde o último registro e mudava sozinho
function buscarMonitoramento(idEmpresa) {

    var instrucaoSql = `SELECT
                        onibus.placa,
                        linha.id_linha,
                        linha.regiao,
                        linha.codigo AS linha,
                        sensor.status_sensor,
                        onibus.capacidade_maxima AS capacidade,
                        SUM(registro_sensor.movimento_entrada) AS entradas,
                        SUM(COALESCE(registro_sensor.movimento_saida, 0)) AS saidas,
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
                    GROUP BY onibus.placa, linha.id_linha, linha.regiao, linha.codigo,
                             sensor.status_sensor, onibus.capacidade_maxima
                    ORDER BY onibus.placa`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// Gráfico 3: uma linha por viagem da linha escolhida no período do filtro (últimos 7 ou 28 dias)
// (a separação por dia da semana e faixa de horário é feita no JS da dashboard)
function buscarPadraoSemanal(idEmpresa, idLinha, dias) {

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
                      AND viagem.dt_viagem BETWEEN CURDATE() - INTERVAL ${dias} DAY AND CURDATE() - INTERVAL 1 DAY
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
