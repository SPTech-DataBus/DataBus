var express = require("express");
var router = express.Router();

var kpiController = require("../controllers/kpiController");

// Recebe o id da empresa logada e direciona para a função de cada KPI no kpiController.js
router.get("/remanejamento/:idEmpresa", function (req, res) {
    kpiController.buscarRemanejamento(req, res);
});

router.get("/linhas-fora-faixa/:idEmpresa", function (req, res) {
    kpiController.buscarLinhasForaFaixa(req, res);
});

router.get("/alertas/:idEmpresa", function (req, res) {
    kpiController.buscarAlertas(req, res);
});

module.exports = router;
