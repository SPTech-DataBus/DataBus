var express = require("express");
var router = express.Router();

var graficoController = require("../controllers/graficoController");

// Recebe o id da empresa logada e direciona para a função de cada gráfico no graficoController.js
router.get("/remanejamento/:idEmpresa", function (req, res) {
    graficoController.buscarRemanejamento(req, res);
});

router.get("/monitoramento/:idEmpresa", function (req, res) {
    graficoController.buscarMonitoramento(req, res);
});

module.exports = router;
