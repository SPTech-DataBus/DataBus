// Monta o SELECT base dos filtros da dashboard: ocupação de cada viagem finalizada,
// igual à vw_ocupacao_viagem do script.sql, mas com o período escolhido no filtro (7 ou 28 dias)
// e, se escolhidos, o tipo de linha (regiao) e a linha.
//    periodo: 'atual' = últimos N dias | 'anterior' = os N dias antes
// Os valores de filtros já chegam validados pelo filtros.js (controllers)
function montarOcupacaoViagem(idEmpresa, filtros) {
    var dias = filtros.dias;

    var filtroRegiao = '';
    if (filtros.regiao != undefined) {
        filtroRegiao = `AND linha.regiao = '${filtros.regiao}'`;
    }

    var filtroLinha = '';
    if (filtros.idLinha != undefined) {
        filtroLinha = `AND linha.id_linha = ${filtros.idLinha}`;
    }

    return `SELECT
                linha.id_linha,
                linha.regiao,
                linha.codigo AS linha,
                onibus.id_onibus,
                viagem.id_viagem,
                CASE
                    WHEN viagem.dt_viagem >= CURDATE() - INTERVAL ${dias} DAY THEN 'atual'
                    ELSE 'anterior'
                END AS periodo,
                onibus.capacidade_maxima AS capacidade,
                SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)) AS passageiros,
                ROUND((SUM(registro_sensor.movimento_entrada) - SUM(COALESCE(registro_sensor.movimento_saida, 0)))
                      / onibus.capacidade_maxima * 100, 1) AS ocupacao
            FROM viagem
            JOIN linha ON linha.id_linha = viagem.fk_linha
            JOIN onibus ON onibus.id_onibus = viagem.fk_onibus
            JOIN sensor ON sensor.fk_onibus = onibus.id_onibus
            JOIN registro_sensor ON registro_sensor.fk_sensor = sensor.id_sensor
                AND registro_sensor.data_hora BETWEEN viagem.dt_hora_inicio AND viagem.dt_hora_fim
            WHERE linha.fk_empresa = ${idEmpresa}
              AND viagem.dt_viagem BETWEEN CURDATE() - INTERVAL ${dias * 2} DAY AND CURDATE() - INTERVAL 1 DAY
              ${filtroRegiao}
              ${filtroLinha}
            GROUP BY linha.id_linha, linha.regiao, linha.codigo, onibus.id_onibus, viagem.id_viagem,
                     viagem.dt_viagem, onibus.capacidade_maxima`;
}

module.exports = {
    montarOcupacaoViagem
}
