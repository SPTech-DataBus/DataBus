var database = require("../database/config");

// As três funções usam as VIEWs do script.sql e devolvem uma linha por período ('atual' e 'anterior').
// As porcentagens e a comparação entre os períodos são calculadas no JS da dashboard.

// KPI 1: quantidade de pares origem → destino (cada origem recebe um destino, como na tabela da dashboard)
// e quantos são prioritários (origem abaixo de 50%). O papel é separado pela ocupação, e não pelo texto
// da coluna papel, pelo mesmo erro de collation que acontece com o periodo
function buscarRemanejamento(idEmpresa) {

    var instrucaoSql = `SELECT
                        periodo,
                        LEAST(SUM(ocupacao <= 105), SUM(ocupacao > 105)) AS qtd_pares,
                        LEAST(SUM(ocupacao < 50), SUM(ocupacao > 105)) AS qtd_prioritarias
                    FROM vw_kpi_remanejamento
                    WHERE fk_empresa = ${idEmpresa}
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// KPI 2: total de linhas e quantas ficaram fora da faixa adequada (70% a 100%)
function buscarLinhasForaFaixa(idEmpresa) {

    var instrucaoSql = `SELECT
                        periodo,
                        COUNT(*) AS total_linhas,
                        SUM(fora_faixa) AS qtd_fora_faixa
                    FROM vw_kpi_linhas_fora_faixa
                    WHERE fk_empresa = ${idEmpresa}
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

// KPI 3: total de viagens e quantas tiveram alerta (alta > 105% ou baixa < 70%)
function buscarAlertas(idEmpresa) {

    var instrucaoSql = `SELECT
                        periodo,
                        COUNT(*) AS total_viagens,
                        SUM(alerta) AS qtd_alertas
                    FROM vw_kpi_alertas_viagem
                    WHERE fk_empresa = ${idEmpresa}
                    GROUP BY periodo`;

    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql);
}

module.exports = {
    buscarRemanejamento,
    buscarLinhasForaFaixa,
    buscarAlertas
}
