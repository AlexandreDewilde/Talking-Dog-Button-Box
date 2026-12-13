// ============================================================================
// Talking Dog Button Box — ESP32 + MAX98357A (I2S) Firmware
// ============================================================================
// Hardware (100% solder-free build):
//   - ESP32 DevKit (30-pin or 38-pin, with pre-soldered headers)
//   - MAX98357A mono Class-D I2S amplifier (3 W, with pre-soldered headers + screw terminal)
//   - 4 Ω / 3 W speaker
//   - 4x arcade buttons (Normally Open microswitch: NO + COM)
//
// No-GND-splitter wiring trick:
//   Each button connects to two adjacent GPIO pins on the ESP32:
//   - NO  blade -> `signalPin` (INPUT_PULLUP)
//   - COM blade -> `groundPin` (OUTPUT set LOW = 0 V)
// ============================================================================

#include <Arduino.h>
#include <driver/i2s.h>
#include "sounds.h"

// --- I2S Pins -> MAX98357A ---
#define PIN_BCLK 26   // BCLK (bit clock)
#define PIN_LRC  25   // LRC / WS (word select)
#define PIN_DIN  22   // DIN (audio data)
#define PIN_LED   2   // Built-in blue LED (lights up while playing)

// --- Audio Settings ---
constexpr int   SAMPLE_RATE = 16000;  // 16 kHz mono 16-bit PCM (matches sounds.h)
constexpr float VOLUME      = 1.0f;   // 0.0 to 1.0 (1.0 = max)
constexpr unsigned long COOLDOWN_MS = 400; // minimum delay between triggers per button
constexpr unsigned long DEBOUNCE_MS = 20;  // mechanical switch debounce

struct Button {
  int signalPin;
  int groundPin;
  const char* label;
  const int16_t* clip;
  uint32_t clipLen;
};

// --- Button <-> Pin <-> Phrase Mapping ---
// Update order or clip names after running scripts/wav_to_header.py
Button buttons[4] = {
  {32, 33, "Button 1 (D32/D33) -> I want a cream carton!", sound_carton, sound_carton_len},
  {27, 14, "Button 2 (D27/D14) -> I'm hungry!",            sound_hungry, sound_hungry_len},
  {21, 19, "Button 3 (D21/D19) -> Let's go for a walk!",   sound_walk,   sound_walk_len},
  {17, 16, "Button 4 (TX2/RX2) -> Go wee!",                sound_gowee,  sound_gowee_len},
};

unsigned long lastPressMs[4] = {0, 0, 0, 0};

void setupI2S() {
  i2s_config_t cfg = {};
  cfg.mode = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_TX);
  cfg.sample_rate = SAMPLE_RATE;
  cfg.bits_per_sample = I2S_BITS_PER_SAMPLE_16BIT;
  cfg.channel_format = I2S_CHANNEL_FMT_RIGHT_LEFT;
  cfg.communication_format = I2S_COMM_FORMAT_STAND_I2S;
  cfg.dma_buf_count = 8;
  cfg.dma_buf_len = 256;
  cfg.tx_desc_auto_clear = true;  // clean silence between clips

  i2s_pin_config_t pins = {};
  pins.mck_io_num = I2S_PIN_NO_CHANGE;
  pins.bck_io_num = PIN_BCLK;
  pins.ws_io_num = PIN_LRC;
  pins.data_out_num = PIN_DIN;
  pins.data_in_num = I2S_PIN_NO_CHANGE;

  i2s_driver_install(I2S_NUM_0, &cfg, 0, nullptr);
  i2s_set_pin(I2S_NUM_0, &pins);
}

// Plays a 16-bit mono 16 kHz PCM clip stored in flash memory
void playClip(const int16_t* data, uint32_t len) {
  int16_t buf[256 * 2];
  int n = 0;

  for (uint32_t i = 0; i < len; i++) {
    int16_t s = (int16_t)(data[i] * VOLUME);
    buf[n++] = s;  // left channel
    buf[n++] = s;  // right channel

    if (n == 512 || i == len - 1) {
      size_t written = 0;
      i2s_write(I2S_NUM_0, buf, n * sizeof(int16_t), &written, portMAX_DELAY);
      n = 0;
    }
  }
  i2s_zero_dma_buffer(I2S_NUM_0);
  delay(50);
}

void setup() {
  Serial.begin(115200);
  pinMode(PIN_LED, OUTPUT);

  for (auto& b : buttons) {
    pinMode(b.groundPin, OUTPUT);
    digitalWrite(b.groundPin, LOW);
    pinMode(b.signalPin, INPUT_PULLUP);
  }

  setupI2S();

  Serial.println("\n=== Talking Dog Button Box: Ready ===");
  Serial.println("Press any button to log its pin pair and play its voice clip.");
}

void loop() {
  for (int i = 0; i < 4; i++) {
    if (digitalRead(buttons[i].signalPin) == LOW && millis() - lastPressMs[i] > COOLDOWN_MS) {
      delay(DEBOUNCE_MS);
      if (digitalRead(buttons[i].signalPin) != LOW) continue;

      Serial.println(buttons[i].label);
      digitalWrite(PIN_LED, HIGH);
      playClip(buttons[i].clip, buttons[i].clipLen);
      digitalWrite(PIN_LED, LOW);
      lastPressMs[i] = millis();
    }
  }
  delay(5);
}
