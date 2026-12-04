// =====================================================================================
// RESUMO DAS ALTERAÇÕES (marcadas no código com [NOVO] e [ALTERADO])
// - Simulação de 16 ônibus (8 municipais e 8 intermunicipais), todos da empresa 1 e com
//   viagem em andamento hoje. Antes eram 3, e o sensor 3 era de um ônibus da empresa 2
//   sem viagem, por isso nunca aparecia na dashboard.
// - As regras de cada cenário ficam na constante CENARIOS, seguindo as 5 faixas de ocupação:
//   baixa < 70% · atenção baixa 70% a 75% · adequada acima de 75% até 100%
//   · atenção alta acima de 100% até 105% · alta acima de 105%
// - As três funções simularBaixaOcupacao / simularOcupacaoAdequada / simularAltaOcupacao
//   viraram duas funções genéricas: registrarEntradas e registrarSaidas.
// - A ocupação inicial de cada ônibus é lida do banco (antes começava sempre em 40/80/28
//   e ficava diferente da dashboard a cada reinício).
// - Uma passagem só conta quando chega "1" depois de um "0" (antes cada "1" contava).
// - Nova rota /simulacao, lista do /sensores/digital limitada e erro de início tratado.
// =====================================================================================

// Importa as bibliotecas necessárias
const serialport = require('serialport');
const express = require('express');
const mysql = require('mysql2');

// Constantes para configurações
const SERIAL_BAUD_RATE = 9600;
const SERVIDOR_PORTA = 3300;

// Habilita ou desabilita a inserção de dados no banco de dados
const HABILITAR_OPERACAO_INSERIR = true;

// [NOVO] guarda só os últimos valores recebidos do Arduino (antes a lista crescia para sempre)
const MAXIMO_VALORES_GUARDADOS = 100;

// [NOVO] cenários da simulação, em % de ocupação, seguindo as faixas da dashboard:
//   baixa:         abaixo de 70%
//   atenção baixa: de 70% a 75%
//   adequada:      acima de 75% até 100%
//   atenção alta:  acima de 100% até 105%
//   alta:          acima de 105%
// Cada cenário fica preso dentro da sua faixa, então o ônibus nunca muda de classificação na demonstração.
// - minimo / maximo: limites do cenário (ninguém desce abaixo do mínimo nem sobe acima do máximo)
// - entradasPorPassagem: quantos passageiros entram cada vez que alguém passa na frente do sensor
// - saidasPorCiclo / intervaloSaidaMs: quantos passageiros descem e de quanto em quanto tempo
// (substitui os números que antes ficavam escritos dentro de cada função de simulação)
const CENARIOS = {
    baixa: {
        nome: 'Baixa ocupação',
        minimo: 25,
        maximo: 65,
        entradasPorPassagem: 2,
        saidasPorCiclo: 3,
        intervaloSaidaMs: 4000
    },
    atencaoBaixa: {
        nome: 'Atenção: baixa ocupação',
        minimo: 70,
        maximo: 75,
        entradasPorPassagem: 1,
        saidasPorCiclo: 1,
        intervaloSaidaMs: 5000
    },
    adequada: {
        nome: 'Ocupação adequada',
        minimo: 76,
        maximo: 98,
        entradasPorPassagem: 2,
        saidasPorCiclo: 2,
        intervaloSaidaMs: 6000
    },
    atencaoAlta: {
        nome: 'Atenção: alta ocupação',
        minimo: 101,
        maximo: 105,
        entradasPorPassagem: 1,
        saidasPorCiclo: 1,
        intervaloSaidaMs: 5000
    },
    alta: {
        nome: 'Alta ocupação',
        minimo: 106,
        maximo: 120,
        entradasPorPassagem: 3,
        saidasPorCiclo: 1,
        intervaloSaidaMs: 8000
    }
};

// [NOVO] ônibus da demonstração: 8 de cada tipo de linha, todos da empresa 1 (Mobi Brasil)
// e com viagem em andamento hoje, por isso aparecem no monitoramento da dashboard.
// (antes eram as constantes SENSOR_ADEQUADO = 1, SENSOR_ALTA = 2 e SENSOR_BAIXA = 3)
const ONIBUS_SIMULADOS = [
    // MUNICIPAL (aparecem com o filtro "Municipal" da dashboard)
    { tipo: 'Municipal', idSensor: 11, cenario: 'baixa' },              // QRS9E10 · linha 5106-10
    { tipo: 'Municipal', idSensor: 9, cenario: 'adequada' },            // GHK7C21 · linha 8700-10
    { tipo: 'Municipal', idSensor: 8, cenario: 'atencaoAlta' },         // FRT2B45 · linha 8700-10
    { tipo: 'Municipal', idSensor: 10, cenario: 'alta' },               // MNP3D88 · linha 5106-10
    { tipo: 'Municipal', idSensor: 12, cenario: 'baixa' },              // DBM0001 · linha 1180-10
    { tipo: 'Municipal', idSensor: 13, cenario: 'baixa' },              // DBM0002 · linha 6200-10
    { tipo: 'Municipal', idSensor: 14, cenario: 'alta' },               // DBM0003 · linha 3301-10
    { tipo: 'Municipal', idSensor: 15, cenario: 'baixa' },              // DBM0004 · linha 4310-10

    // INTERMUNICIPAL (aparecem com o filtro "Intermunicipal" da dashboard)
    { tipo: 'Intermunicipal', idSensor: 7, cenario: 'baixa' },          // LEO6671 · linha 607C-10
    { tipo: 'Intermunicipal', idSensor: 6, cenario: 'atencaoBaixa' },   // JCC3412 · linha 607C-10
    { tipo: 'Intermunicipal', idSensor: 1, cenario: 'adequada' },       // ABC1134 · linha 8144-22
    { tipo: 'Intermunicipal', idSensor: 2, cenario: 'alta' },           // CBA1234 · linha 8144-22
    { tipo: 'Intermunicipal', idSensor: 18, cenario: 'alta' },          // DBI0001 · linha 9050-22
    { tipo: 'Intermunicipal', idSensor: 19, cenario: 'alta' },          // DBI0002 · linha 9001-22
    { tipo: 'Intermunicipal', idSensor: 20, cenario: 'baixa' },         // DBI0003 · linha 9410-22
    { tipo: 'Intermunicipal', idSensor: 21, cenario: 'alta' }           // DBI0004 · linha 9740-22
];

// [NOVO] ocupação atual do ônibus do sensor, calculada igual à dashboard:
// entradas - saídas desde o início da viagem em andamento hoje
const SQL_OCUPACAO_ATUAL = `SELECT
        onibus.placa,
        onibus.capacidade_maxima AS capacidade,
        linha.codigo AS linha,
        linha.regiao,
        COALESCE(SUM(registro_sensor.movimento_entrada), 0)
            - COALESCE(SUM(registro_sensor.movimento_saida), 0) AS passageiros
    FROM sensor
    JOIN onibus ON onibus.id_onibus = sensor.fk_onibus
    JOIN viagem ON viagem.fk_onibus = onibus.id_onibus
        AND viagem.dt_viagem = CURDATE()
        AND viagem.dt_hora_fim IS NULL
    JOIN linha ON linha.id_linha = viagem.fk_linha
    LEFT JOIN registro_sensor ON registro_sensor.fk_sensor = sensor.id_sensor
        AND registro_sensor.data_hora >= viagem.dt_hora_inicio
    WHERE sensor.id_sensor = ?
    GROUP BY onibus.placa, onibus.capacidade_maxima, linha.codigo, linha.regiao`;

// [NOVO] ônibus que conseguiram ser carregados do banco (os que não têm viagem hoje ficam de fora)
// (substitui as variáveis passageirosAdequado, passageirosAlta e passageirosBaixa)
const onibusAtivos = [];

// [NOVO] grava um movimento no banco (o INSERT é o mesmo que antes se repetia em cada função)
async function registrarMovimento(poolBancoDados, idSensor, entradas, saidas) {
    await poolBancoDados.execute(
        'INSERT INTO registro_sensor (movimento_entrada, movimento_saida, fk_sensor) VALUES (?, ?, ?)',
        [entradas, saidas, idSensor]
    );
}

// [NOVO] lê do banco a ocupação atual de cada ônibus. Antes os contadores começavam sempre em
// 40/80/28 e, a cada reinício, ficavam diferentes do que o banco (e a dashboard) mostrava
async function carregarOnibus(poolBancoDados) {

    for (const simulado of ONIBUS_SIMULADOS) {

        const [linhas] = await poolBancoDados.execute(SQL_OCUPACAO_ATUAL, [simulado.idSensor]);

        if (linhas.length == 0) {
            console.warn(`⚠ Sensor ${simulado.idSensor}: o ônibus não tem viagem em andamento hoje. Ele não vai aparecer na dashboard e ficou fora da simulação.`);
            continue;
        }

        const dados = linhas[0];

        if (dados.regiao != simulado.tipo) {
            console.warn(`⚠ Sensor ${simulado.idSensor}: a linha ${dados.linha} é ${dados.regiao}, mas está configurada como ${simulado.tipo}.`);
        }

        const cenario = CENARIOS[simulado.cenario];
        const capacidade = Number(dados.capacidade);

        onibusAtivos.push({
            tipo: dados.regiao,
            idSensor: simulado.idSensor,
            placa: dados.placa,
            linha: dados.linha,
            capacidade: capacidade,
            cenario: cenario,
            passageiros: Number(dados.passageiros),
            // as faixas estão em %, aqui viram quantidade de passageiros para a capacidade do ônibus
            limiteMinimo: Math.ceil(cenario.minimo * capacidade / 100),
            limiteMaximo: Math.floor(cenario.maximo * capacidade / 100)
        });
    }
}

// [NOVO] se o ônibus começou fora da faixa do cenário, grava um único ajuste para ele já começar certo
// (ex.: estava com 95 passageiros e o cenário é baixa ocupação → desce 30 de uma vez)
async function ajustarParaFaixa(poolBancoDados, onibus) {

    if (onibus.passageiros > onibus.limiteMaximo) {
        const diferenca = onibus.passageiros - onibus.limiteMaximo;
        await registrarMovimento(poolBancoDados, onibus.idSensor, 0, diferenca);
        onibus.passageiros = onibus.limiteMaximo;
        console.log(`Ajuste inicial ${onibus.placa}: ${diferenca} passageiros desceram`);

    } else if (onibus.passageiros < onibus.limiteMinimo) {
        const diferenca = onibus.limiteMinimo - onibus.passageiros;
        await registrarMovimento(poolBancoDados, onibus.idSensor, diferenca, 0);
        onibus.passageiros = onibus.limiteMinimo;
        console.log(`Ajuste inicial ${onibus.placa}: ${diferenca} passageiros subiram`);
    }
}

// [ALTERADO] alguém passou na frente do sensor: entram passageiros no ônibus, até o máximo do cenário
// (antes era a parte de ENTRADA de cada função simularBaixaOcupacao / simularOcupacaoAdequada / simularAltaOcupacao)
async function registrarEntradas(poolBancoDados, onibus) {

    for (let i = 0; i < onibus.cenario.entradasPorPassagem; i++) {

        if (onibus.passageiros < onibus.limiteMaximo) {
            onibus.passageiros++; // conta antes de gravar para as saídas não usarem um valor velho
            await registrarMovimento(poolBancoDados, onibus.idSensor, 1, 0);
        }
    }
}

// [ALTERADO] de tempos em tempos descem passageiros, até o mínimo do cenário
// (antes era a parte de SAIDA de cada função de simulação)
async function registrarSaidas(poolBancoDados, onibus) {

    for (let i = 0; i < onibus.cenario.saidasPorCiclo; i++) {

        if (onibus.passageiros > onibus.limiteMinimo) {
            onibus.passageiros--;
            await registrarMovimento(poolBancoDados, onibus.idSensor, 0, 1);
        }
    }
}

// [NOVO] tabela no terminal com a situação de cada ônibus
// (antes eram 3 console.log separados, um em cada função de simulação)
function mostrarSituacao() {

    const tabela = onibusAtivos.map((onibus) => ({
        tipo: onibus.tipo,
        placa: onibus.placa,
        linha: onibus.linha,
        cenario: onibus.cenario.nome,
        ocupacao: `${Math.round(onibus.passageiros / onibus.capacidade * 100)}%`
    }));

    console.table(tabela);
}

const serial = async (valoresSensorDigital) => {

    // Conexão com o banco de dados MySQL
    let poolBancoDados = mysql.createPool(
        {
            host: 'localhost',
            user: 'aluno',
            password: 'Sptech#2024',
            database: 'DataBus',
            port: 3307
        }
    ).promise();

    // [NOVO] prepara os ônibus da demonstração antes de começar a ler o Arduino
    await carregarOnibus(poolBancoDados);

    if (HABILITAR_OPERACAO_INSERIR) {
        for (const onibus of onibusAtivos) {
            await ajustarParaFaixa(poolBancoDados, onibus);
        }
    }

    console.log('Ônibus da demonstração:');
    mostrarSituacao();

    // Lista as portas seriais disponíveis
    const portas = await serialport.SerialPort.list();

    // Procura pelo Arduino
    const portaArduino = portas.find(
        (porta) => porta.vendorId == 2341 && porta.productId == 43
    );

    if (!portaArduino) {

        throw new Error(
            'O Arduino não foi encontrado em nenhuma porta serial'
        );
    }

    // Configura a porta serial
    const arduino = new serialport.SerialPort(
        {
            path: portaArduino.path,
            baudRate: SERIAL_BAUD_RATE
        }
    );

    // Evento quando a porta serial é aberta
    arduino.on('open', () => {

        console.log(
            `A leitura do Arduino foi iniciada na porta ${portaArduino.path} utilizando Baud Rate de ${SERIAL_BAUD_RATE}`
        );
    });

    // [NOVO] último valor recebido: uma passagem só conta quando chega "1" depois de um "0".
    // Assim, mesmo que o Arduino mande "1" várias vezes enquanto a pessoa está na frente,
    // conta só uma passagem (funciona com o código novo e com o antigo do Arduino)
    let ultimoMovimento = 0;

    arduino.pipe(
        new serialport.ReadlineParser({ delimiter: '\r\n' })
    ).on('data', async (data) => {

        // [ALTERADO] não escreve mais "Dado recebido" no terminal a cada leitura
        // (com o Arduino lendo a cada 0,2 s, o terminal ficaria cheio de "0")
        const valores = data.split(';');
        const movimento = parseInt(valores[0]);

        // [NOVO] ignora linhas que não são número (ex.: lixo na serial quando o Arduino reinicia)
        if (isNaN(movimento)) {
            return;
        }

        // Armazena os valores recebidos
        valoresSensorDigital.push(movimento);

        // [NOVO] mantém só os últimos valores
        if (valoresSensorDigital.length > MAXIMO_VALORES_GUARDADOS) {
            valoresSensorDigital.shift();
        }

        // [ALTERADO] antes qualquer "1" contava uma entrada; agora só o "1" que vem depois de um "0"
        const alguemPassou = movimento == 1 && ultimoMovimento != 1;
        ultimoMovimento = movimento;

        if (!alguemPassou || !HABILITAR_OPERACAO_INSERIR) {
            return;
        }

        try {

            console.log('-----------------------------');
            console.log('Passagem detectada pelo Arduino!');

            // [ALTERADO] entram passageiros em todos os ônibus da demonstração
            // (antes chamava as 3 funções de simulação, uma para cada sensor)
            for (const onibus of onibusAtivos) {
                await registrarEntradas(poolBancoDados, onibus);
            }

            mostrarSituacao();

        } catch (erro) {

            console.error(
                'Erro ao registrar entrada:',
                erro
            );
        }
    });

    if (HABILITAR_OPERACAO_INSERIR) {

        // [ALTERADO] um setInterval de saída para cada ônibus, no intervalo do seu cenário
        // (antes eram 3 setInterval fixos de 4, 6 e 8 segundos, um para cada sensor)
        for (const onibus of onibusAtivos) {

            setInterval(async () => {

                try {

                    await registrarSaidas(poolBancoDados, onibus);

                } catch (erro) {

                    console.error(`Erro na saída do ônibus ${onibus.placa}:`, erro);
                }

            }, onibus.cenario.intervaloSaidaMs);
        }
    }

    // Tratamento de erros do Arduino
    arduino.on('error', (mensagem) => {

        console.error(
            `Erro no Arduino (Mensagem: ${mensagem})`
        );
    });
}


const servidor = (
    valoresSensorAnalogico,
    valoresSensorDigital
) => {

    const app = express();

    // Configurações de requisição e resposta
    app.use((request, response, next) => {

        response.header('Access-Control-Allow-Origin', '*');

        response.header(
            'Access-Control-Allow-Headers',
            'Origin, Content-Type, Accept'
        );

        next();
    });

    // Inicia o servidor
    app.listen(SERVIDOR_PORTA, () => {

        console.log(
            `API executada com sucesso na porta ${SERVIDOR_PORTA}`
        );
    });

    // Endpoint para valores analógicos
    app.get('/sensores/analogico', (_, response) => {

        return response.json(valoresSensorAnalogico);
    });

    // Endpoint para valores digitais
    app.get('/sensores/digital', (_, response) => {

        return response.json(valoresSensorDigital);
    });

    // [NOVO] endpoint com a situação atual de cada ônibus da demonstração
    // (http://localhost:3300/simulacao)
    app.get('/simulacao', (_, response) => {

        return response.json(onibusAtivos.map((onibus) => ({
            tipo: onibus.tipo,
            placa: onibus.placa,
            linha: onibus.linha,
            cenario: onibus.cenario.nome,
            passageiros: onibus.passageiros,
            capacidade: onibus.capacidade
        })));
    });
}

(async () => {

    const valoresSensorAnalogico = [];
    const valoresSensorDigital = [];

    // [NOVO] try/catch: antes, se o Arduino não fosse encontrado ou o banco estivesse fora,
    // o programa caía com um erro sem tratamento
    try {

        // Inicia a comunicação serial
        await serial(valoresSensorDigital);

        // Inicia o servidor web
        servidor(
            valoresSensorAnalogico,
            valoresSensorDigital
        );

    } catch (erro) {

        console.error('Não foi possível iniciar a API:', erro.message);
        process.exit(1);
    }
})();
