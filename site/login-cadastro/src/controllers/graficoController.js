var graficoModel = require("../models/graficoModel");
var filtros = require("./filtros");

// Mesmo padrão do kpiController: sempre responde 200 com a lista (mesmo vazia), assim a dashboard não quebra

function buscarRemanejamento(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando o gráfico de remanejamento da empresa ${idEmpresa}`);

    graficoModel.buscarRemanejamento(idEmpresa, filtros.lerFiltros(req)).then(function (resultado) {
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

function buscarPadraoSemanal(req, res) {

    var idEmpresa = req.params.idEmpresa;
    var idLinha = req.params.idLinha;

    console.log(`Recuperando o padrão semanal da linha ${idLinha} da empresa ${idEmpresa}`);

    graficoModel.buscarPadraoSemanal(idEmpresa, idLinha, filtros.lerFiltros(req).dias).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar o padrão semanal.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

function buscarLinhas(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando as linhas da empresa ${idEmpresa}`);

    graficoModel.buscarLinhas(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar as linhas.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

module.exports = {
    buscarRemanejamento,
    buscarMonitoramento,
    buscarPadraoSemanal,
    buscarLinhas
}
