// =====================================================================================
// RESUMO DAS ALTERAÇÕES (marcadas no código com [NOVO] e [ALTERADO])
// - Antes: mandava "1" a cada segundo ENQUANTO tivesse algo na frente do sensor, então a
//   API contava a mesma pessoa várias vezes e a ocupação travava no limite.
// - Agora: manda "1" uma única vez, no momento em que a pessoa aparece na frente do sensor.
// - A leitura passou de 1 s para 0,2 s, para não perder passagens rápidas.
// - Só libera uma nova contagem depois de 3 leituras seguidas sem ninguém (0,6 s), para
//   a oscilação do sensor não contar a mesma pessoa duas vezes.
// =====================================================================================

// [ALTERADO] tirado o ";" do fim do #include (não é necessário e gera aviso na compilação)
#include "Ultrasonic.h"

int pinoTrigger = 12;
int pinoEcho = 13;

HC_SR04 sensor(pinoTrigger, pinoEcho);

// [NOVO] distância (em cm) em que consideramos que tem uma pessoa na frente do sensor
// (antes os valores 10 e 100 ficavam escritos direto dentro do if)
const float DISTANCIA_MINIMA = 10;
const float DISTANCIA_MAXIMA = 100;

// [NOVO] quantas leituras seguidas "sem ninguém" para considerar que a pessoa já passou
// (evita contar a mesma pessoa duas vezes quando a leitura do sensor oscila)
const int LEITURAS_PARA_LIBERAR = 3;

// [NOVO] lembra se a pessoa ainda está na frente e quantas leituras vazias vieram em seguida
bool pessoaNaFrente = false;
int leiturasVazias = 0;

void setup() {
  Serial.begin(9600);
}

void loop() {
  float distancia = sensor.distance();
  bool temAlguem = distancia >= DISTANCIA_MINIMA && distancia <= DISTANCIA_MAXIMA;

  if (temAlguem) {
    leiturasVazias = 0;

    // [ALTERADO] manda "1" só no momento em que a pessoa aparece,
    // e não a cada leitura enquanto ela continua na frente
    if (!pessoaNaFrente) {
      pessoaNaFrente = true;
      Serial.println("1");
    } else {
      Serial.println("0");
    }
  } else {
    // [NOVO] conta as leituras vazias e libera a próxima contagem depois de 3 seguidas
    leiturasVazias++;

    if (leiturasVazias >= LEITURAS_PARA_LIBERAR) {
      pessoaNaFrente = false;
    }

    Serial.println("0");
  }

  // [ALTERADO] antes era delay(1000): lendo a cada 0,2 s nenhuma passagem rápida é perdida
  delay(200);
}
