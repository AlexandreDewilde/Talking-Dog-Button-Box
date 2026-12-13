# Step-by-Step Build Guide — Talking Dog Button Box

This tutorial walks through every step to 3D-print, wire, flash, and assemble your own 4-button talking dog soundboard (~$25 in parts).

> **No soldering required!** This entire project is **100% solder-free** as long as you order the ESP32 and MAX98357A **with pre-soldered header pins** (and screw terminal for the speaker). Everything connects with push-on Dupont jumpers, Faston spade connectors, and screw terminals.

---

## 1. Bill of Materials (BOM)

| Qty | Part | Specifications | Approx. Cost | Search Keywords (AliExpress / Amazon) |
|---|---|---|---|---|
| 4 | **60 mm Dome Arcade Buttons** | Ø63 mm flange, Ø26 mm mounting hole, 3-pin microswitch (or Ø30 mm Sanwa with `body_sanwa30.stl`) | ~$8–12 | `60mm dome arcade push button microswitch` |
| 1 | **ESP32 DevKit (pre-soldered pins)** | 30-pin (or 38-pin) with **soldered headers**, Micro-USB or USB-C | ~$5–7 | `ESP32 DevKit 30 pin soldered` |
| 1 | **MAX98357A I2S Amplifier (pre-soldered)** | Mono Class-D DAC 3 W with **soldered header pins & green screw terminal** | ~$2–4 | `MAX98357A I2S amplifier soldered` |
| 1 | **4 Ω / 3 W Speaker** | Rectangular `45 × 31 × 15 mm` with pre-attached wire leads (or round Ø40 / Ø50 mm) | ~$2–4 | `4 ohm 3W speaker 45x31` (or `40mm`) |
| 1 | **Arcade Wires + Dupont Jumpers** | 8× **4.8 mm female Faston** spade wires (or 2.8 mm depending on microswitch) + female-to-female Dupont jumpers (20 cm) | ~$3–5 | `arcade button wire 4.8mm` + `dupont female to female 20cm` |
| 7 | **M3 × 10 mm Countersunk Screws** | Steel, self-tapping into PLA (or M3 × 5 mm brass inserts with `screw_mode = "m3_insert"`) | ~$2 | `M3x10 countersunk flat head screw` |
| 4 | **Zip-Ties** | 2.5 mm wide (for ESP32, amp, and USB strain-relief anchor) | ~$1 | `2.5mm nylon cable ties` |
| 1 | **Anti-Slip Feet / Mat** | 5× adhesive Ø20 mm silicone pads **or** cut non-slip rug/drawer mat | ~$2–4 | `20mm self adhesive silicone feet` |
| 1 | **USB Data Cable + 5 V Charger** | Must be a **data** cable to flash the ESP32 | spare / ~$3 | — |
| *(opt.)* | **Ø30–32 mm Steel Fender Washers** | Drop into the 2 internal ballast wells for +200–400 g of extra weight | ~$3 | `M10 fender washer 30mm` |
| *(opt.)* | **Hot Glue** | To secure the speaker inside its cradle | — | — |

---

## 2. Step 1 — 3D Printing the Enclosure

Ready-to-slice STL files live in [`cad/stl/`](../cad/stl/):

- `body.stl`: main enclosure (60 mm dome buttons, **26 mm** bore, already flipped upside down for printing)
- `body_sanwa30.stl`: variant for classic **30 mm Sanwa** arcade buttons (`30.2 mm` bore)
- `bottom_plate.stl`: bottom plate (ESP32/amp cradles, recessed zip-tie channels, 5 anti-slip pad pockets, 2 ballast wells)
- `fit_test.stl`: quick 4-bore fit-test gauge (`24.5` / `26.0` / `28.5` / `30.2 mm`)

> **Optional but recommended:** print `fit_test.stl` (~35 min, ~12 g) first if your buttons come from a different seller, to confirm the exact thread bore diameter before printing the full body.

### Recommended Slicer Settings (PLA or PETG)

The enclosure prints **completely support-free**: `body.stl` prints upside down (top face on the bed, 45° perimeter bevel) and `bottom_plate.stl` prints flat.

| Setting | Recommended Value | Notes |
|---|---|---|
| Material | **PLA** or **PETG** | Rigid PLA handles downward paw-slap compression very well |
| Nozzle | 0.4 mm | Also works with 0.6 mm |
| Layer Height | **0.24 – 0.28 mm** | Great strength-to-speed balance |
| Wall Loops (Perimeters) | **4 – 5** | Essential for paw impact resistance and solid M3 screw threads |
| Infill | **15 – 20% Gyroid** | Plenty stiff thanks to the 7 pillars and internal ribs |
| Supports | **Disabled** | 45° top bevel + 45° chevron USB arch = zero supports |
| Minimum Bed Size | **220 × 220 mm** | Footprint is 204 × 204 mm (fits Neptune 3 Pro, Bambu P1S/A1, Prusa MK4, etc.) |

Estimated print time at 0.28 mm: **~12–14 h** for `body.stl` (~310 g) + **~3–4 h** for `bottom_plate.stl` (~110 g) on a bed-slinger printer (roughly **2× faster** on a CoreXY printer like a Bambu Lab P1S).

### Customizing the Parametric Model (OpenSCAD)

Open [`cad/dog_button_box.scad`](../cad/dog_button_box.scad) in OpenSCAD and edit the parameters at the top of the file:

```openscad
hole_d       = 26.0;        // 26.0 (Ø60 dome) | 28.5 (Happ) | 30.2 (Ø30 Sanwa)
speaker_type = "rect";      // "rect" (45×31 mm) | "round40" | "round50"
screw_mode   = "m3_direct"; // "m3_direct" | "m3_insert" | "m4_direct"
antislip     = "pads";      // "pads" (5× Ø22 mm) | "mat" | "flat"
paw_emblem   = true;        // debossed paw print on the front face
weight_wells = true;        // 2 internal ballast wells
```

Then regenerate all STLs and preview renders with:

```bash
./cad/build.sh all
```

---

## 3. Step 2 — Preparing Your Voice Clips

Four sample clips are included in [`audio/`](../audio/) and pre-compiled into [`firmware/src/sounds.h`](../firmware/src/sounds.h):
1. *"I want a cream carton!"*
2. *"I'm hungry!"*
3. *"Let's go for a walk!"*
4. *"Go wee!"*

### Option A — Record Your Own Voice (Free, Recommended for Dogs)

1. Record 4 short voice clips (1–2 seconds each, using your phone or Audacity) as `.wav`, `.mp3`, `.m4a`, or `.ogg`.
2. Run the conversion script (requires Python 3 and `ffmpeg`):

```bash
python3 scripts/wav_to_header.py \
  --clip sound_carton=my_clips/treat.wav \
  --clip sound_hungry=my_clips/food.wav \
  --clip sound_walk=my_clips/walk.wav \
  --clip sound_gowee=my_clips/outside.wav \
  --boost 3.0
```

The script automatically trims silence, converts to 16 kHz mono 16-bit PCM, applies soft dynamic compression (`--boost 3.0`) for **maximum loudness** on a 3 W speaker, and writes [`firmware/src/sounds.h`](../firmware/src/sounds.h).

### Option B — Synthesize Voices via ElevenLabs (Optional)

1. Copy `.env.example` to `.env` and add your `ELEVENLABS_API_KEY`.
2. Run:

```bash
python3 scripts/generate_elevenlabs.py \
  --phrase carton="I want a cream carton!" \
  --phrase hungry="I'm hungry!" \
  --phrase walk="Let's go for a walk!" \
  --phrase gowee="Go wee!"
```

---

## 4. Step 3 — Electronics Wiring (100% Solder-Free)

![Wiring Diagram](wiring_diagram.svg)

No soldering iron is needed for any step below: plug female-to-female Dupont jumpers between the ESP32 and MAX98357A, clamp the speaker wires into the green screw terminal, and clip push-on Faston connectors onto the arcade buttons.

### A. MAX98357A Amplifier ↔ ESP32

| MAX98357A | ESP32 DevKit | Function |
|---|---|---|
| **VIN** | **VIN** (or **5V**) | 5 V power from USB |
| **GND** | **GND** | Ground |
| **BCLK** | **D26** (GPIO 26) | I2S bit clock |
| **LRC** | **D25** (GPIO 25) | I2S word select |
| **DIN** | **D22** (GPIO 22) | I2S audio data |
| **GAIN** | *(floating or GND)* | Floating = 9 dB · wired to **GND** = **12 dB** (recommended for extra volume) · via 100 kΩ resistor to GND = 15 dB |
| **+ / -** | Speaker **+ / -** | Green screw terminal on the amp |

### B. 4 Arcade Buttons ↔ ESP32 (No Soldering)

Each microswitch has 3 spade blades: **COM**, **NO** (*Normally Open*), and **NC** (*Normally Closed*). Use only **COM** and **NO** with female **Faston** push-on spade connectors.

To avoid needing a GND splitter or breadboard, the firmware drives one neighboring GPIO pin `LOW` (0 V) per button, so every button simply plugs into **2 directly adjacent pins** on the ESP32:

| Button | **NO** Blade → Signal | **COM** Blade → Software Ground | Default Phrase |
|---|---|---|---|
| **Button 1** | **D32** | **D33** | *"I want a cream carton!"* |
| **Button 2** | **D27** | **D14** | *"I'm hungry!"* |
| **Button 3** | **D21** | **D19** | *"Let's go for a walk!"* |
| **Button 4** | **TX2** (GPIO 17) | **RX2** (GPIO 16) | *"Go wee!"* |

> **Note:** if you have a **38-pin** ESP32 DevKit, simply match the silkscreen labels (`32`, `33`, `27`, `14`, `21`, `19`, `17`/`TX2`, `16`/`RX2`). Avoid `D34` and `D35` — they are input-only and lack internal pull-up resistors.

![Internal wiring inside the enclosure](photos/internal_wiring.jpg)

---

## 5. Step 4 — Flashing the ESP32 (PlatformIO)

1. Install [PlatformIO](https://platformio.org/) (CLI or VS Code extension).
2. Plug the ESP32 into your computer using a **USB data cable**.
3. Build and upload the firmware:

```bash
cd firmware
pio run -t upload
```

4. Open the Serial Monitor to verify which physical button triggers which phrase:

```bash
pio device monitor -b 115200
```

Press each button — the serial output logs:
```text
Button 4 (TX2/RX2) -> Go wee!
```
If a button color plays the wrong phrase, swap the clip entries in the `buttons[4]` array in [`firmware/src/main.cpp`](../firmware/src/main.cpp) and re-run `pio run -t upload`.

---

## 6. Step 5 — Final Assembly

1. **Buttons:** unscrew the 4 locking nuts, drop the buttons in from the top of `body`, and tighten the nuts from underneath. Snap the microswitches and Faston leads onto the button stems.
2. **Speaker:** seat the speaker face-down against the center grille inside its cradle and tack it down with 2 dabs of **hot glue** through the side openings.
3. **Electronics on `bottom_plate`:**
   - Place the **ESP32** in its cradle (USB port facing the `USB ^` label) and secure it with 2 zip-ties (they tuck into the recessed underside channels so the bottom stays completely flat).
   - Place the **MAX98357A** in the `AMP` cradle with 1 zip-tie.
   - Route the USB cable through the rear chevron exit and lock it to the **strain-relief zip-tie anchor** right behind the ESP32 — if your dog pulls the cord, the USB connector stays completely safe.
4. **Ballast (optional, highly effective):** stack Ø30–32 mm steel washers (or coins) with a dab of hot glue inside the 2 circular weight wells.
5. **Closing the enclosure:** drop `bottom_plate` into the bottom recess of `body` and drive the **7× M3 × 10 mm** countersunk screws into the pillars (snug, don't over-torque in PLA).
6. **Anti-slip base:** stick **5× Ø20 mm silicone bumper pads** into the recessed underside pockets (or glue a full sheet of non-slip rubber rug mat across the bottom).

![Finished talking dog button box](photos/hero.jpg)

---

## 7. Troubleshooting (FAQ)

- **The ESP32 does not show up when plugged into USB:**
  Most common cause: a **charge-only USB cable**. Swap to a known data cable. On Linux, make sure your user is in the `dialout` (or `uucp`) group and check for `/dev/ttyUSB0` or `/dev/ttyACM0`.
- **The blue LED blinks when pressing a button, but there is no audio:**
  Double-check the 3 I2S wires (`BCLK → D26`, `LRC → D25`, `DIN → D22`), confirm amp `VIN` is wired to ESP32 `VIN/5V`, and verify the speaker leads are firmly clamped in the green screw terminal.
- **Volume is too quiet:**
  1. Make sure your clips were generated with `--boost 3.0` in `scripts/wav_to_header.py`.
  2. Jumper **GAIN** to **GND** on the MAX98357A with a single wire (boosts amplifier gain from 9 dB to 12 dB).
- **My dog still slides the box across the floor:**
  Fill both internal ballast wells with heavy steel washers and glue a full-coverage rubber anti-slip rug pad underneath the bottom plate.
