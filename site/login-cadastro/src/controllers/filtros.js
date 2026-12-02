// Lê os filtros da dashboard que chegam na URL (?dias=7&regiao=Municipal&linha=3)
// e só deixa passar valores conhecidos, porque eles vão direto para o SQL
function lerFiltros(req) {
    // período histórico: 7 dias (1 semana) ou 28 dias (4 semanas, o padrão)
    var dias = 28;
    if (req.query.dias == '7') {
        dias = 7;
    }

    // tipo de linha: só os dois valores aceitos pela coluna linha.regiao
    var regiao = undefined;
    if (req.query.regiao == 'Municipal' || req.query.regiao == 'Intermunicipal') {
        regiao = req.query.regiao;
    }

    // linha: só número inteiro positivo; vazio = todas as linhas
    var idLinha = Number(req.query.linha);
    if (!Number.isInteger(idLinha) || idLinha <= 0) {
        idLinha = undefined;
    }

    return {
        dias: dias,
        regiao: regiao,
        idLinha: idLinha
    };
}

module.exports = {
    lerFiltros
}
