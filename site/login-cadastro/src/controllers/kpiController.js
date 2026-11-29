var kpiModel = require("../models/kpiModel");

// Sempre responde 200 com a lista (mesmo vazia), assim a dashboard consegue mostrar
// "sem dados" sem quebrar. O 204 do medidaController não tem corpo e o resposta.json() daria erro.

function buscarRemanejamento(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando a KPI de remanejamento da empresa ${idEmpresa}`);

    kpiModel.buscarRemanejamento(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar a KPI de remanejamento.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

function buscarLinhasForaFaixa(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando a KPI de linhas fora da faixa da empresa ${idEmpresa}`);

    kpiModel.buscarLinhasForaFaixa(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar a KPI de linhas fora da faixa.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

function buscarAlertas(req, res) {

    var idEmpresa = req.params.idEmpresa;

    console.log(`Recuperando a KPI de alertas da empresa ${idEmpresa}`);

    kpiModel.buscarAlertas(idEmpresa).then(function (resultado) {
        res.status(200).json(resultado);
    }).catch(function (erro) {
        console.log(erro);
        console.log("Houve um erro ao buscar a KPI de alertas.", erro.sqlMessage);
        res.status(500).json(erro.sqlMessage);
    });
}

module.exports = {
    buscarRemanejamento,
    buscarLinhasForaFaixa,
    buscarAlertas
}
