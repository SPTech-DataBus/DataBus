var graficoModel = require("../models/graficoModel");

// Mesmo padrão do kpiController: sempre responde 200 com a lista (mesmo vazia), assim a dashboard não quebra

function buscarRemanejamento(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando o gráfico de remanejamento da empresa ${idEmpresa}`);

    graficoModel.buscarRemanejamento(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar o gráfico de remanejamento.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

function buscarMonitoramento(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando o monitoramento da frota da empresa ${idEmpresa}`);

    graficoModel.buscarMonitoramento(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar o monitoramento da frota.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

module.exports = {
    buscarRemanejamento,
    buscarMonitoramento
}
