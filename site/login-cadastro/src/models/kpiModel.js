var database = require("../database/config");
var ocupacaoSql = require("./ocupacaoSql");

// As três funções devolvem uma linha por período ('atual' e 'anterior') e seguem a mesma regra das VIEWs
// do script.sql, mas usando o SELECT base do ocupacaoSql.js, que aceita os filtros da dashboard
// (período de 7 ou 28 dias, tipo de linha e linha).
// As porcentagens e a comparação entre os períodos são calculadas no JS da dashboard.

// KPI 1: quantidade de pares origem → destino (cada origem recebe um destino, como na tabela da dashboard)
// e quantos são prioritários (origem abaixo de 50%). Mesma regra da vw_kpi_remanejamento.
// [ALTERADO] usa o período e o tipo de linha: os pares só são montados entre linhas da mesma região,
// como no gráfico 1 (antes usava só o período e misturava municipal com intermunicipal).
// Obs.: a dashboard calcula essa KPI com os dados da rota /graficos/remanejamento, para bater com a tabela
// quando uma linha específica está selecionada
function buscarRemanejamento(idEmpresa, filtros) {

    var filtrosPeriodoERegiao = {
        dias: filtros.dias,
        regiao: filtros.regiao
    };

    var instrucaoSql = `SELECT
                        periodo,
                        LEAST(SUM(ocupacao <= 105), SUM(ocupacao > 105)) AS qtd_pares,
                        LEAST(SUM(ocupacao < 50), SUM(ocupacao > 105)) AS qtd_prioritarias
                    FROM (
                        SELECT
                            periodo,
                            id_linha,
                            ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) AS ocupacao,
                            ROUND(SUM(passageiros) / SUM(capacidade) * 100 * COUNT(DISTINCT id_onibus) / (COUNT(DISTINCT id_onibus) - 1), 1) AS ocupacao_menos_1
                        FROM (${ocupacaoSql.montarOcupacaoViagem(idEmpresa, filtrosPeriodoERegiao)}) AS ocupacao_viagem
                        GROUP BY periodo, id_linha
                        HAVING ocupacao > 105 OR (ocupacao < 70 AND ocupacao_menos_1 <= 100)
                    ) AS candidatas
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// KPI 2: total de linhas e quantas ficaram fora da faixa adequada (acima de 75% até 100%)
// Faixas: baixa < 70% · atenção baixa 70% a 75% · adequada acima de 75% até 100%
//         · atenção alta acima de 100% até 105% · alta acima de 105%
// Fora da faixa adequada = até 75% (baixa ou atenção baixa) ou acima de 100% (atenção alta ou alta)
function buscarLinhasForaFaixa(idEmpresa, filtros) {

    var instrucaoSql = `SELECT
                        periodo,
                        COUNT(*) AS total_linhas,
                        SUM(fora_faixa) AS qtd_fora_faixa
                    FROM (
                        SELECT
                            periodo,
                            id_linha,
                            CASE
                                WHEN ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) <= 75
                                  OR ROUND(SUM(passageiros) / SUM(capacidade) * 100, 1) > 100 THEN 1
                                ELSE 0
                            END AS fora_faixa
                        FROM (${ocupacaoSql.montarOcupacaoViagem(idEmpresa, filtros)}) AS ocupacao_viagem
                        GROUP BY periodo, id_linha
                    ) AS ocupacao_linha
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// KPI 3: total de viagens e quantas tiveram alerta (alta > 105% ou baixa < 70%)
function buscarAlertas(idEmpresa, filtros) {

    var instrucaoSql = `SELECT
                        periodo,
                        COUNT(*) AS total_viagens,
                        SUM(CASE WHEN ocupacao > 105 OR ocupacao < 70 THEN 1 ELSE 0 END) AS qtd_alertas
                    FROM (${ocupacaoSql.montarOcupacaoViagem(idEmpresa, filtros)}) AS ocupacao_viagem
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

module.exports = {
    buscarRemanejamento,
    buscarLinhasForaFaixa,
    buscarAlertas
}
