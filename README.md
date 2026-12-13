# Talking Dog Button Box

A 3D-printed 4-button talking box for dogs built with an ESP32 and arcade buttons.

* **~$25 in parts** — ESP32, MAX98357A I2S amp, 3 W speaker, 4× 60 mm arcade buttons.
* **No soldering required** — Dupont jumpers, push-on Faston spades, and a screw terminal.
* **Heavy & stable** — wide base (`204 × 204 mm`), internal support pillars, anti-slip pad pockets, and optional washer ballast wells so it doesn't fly across the room.
* **No supports to print** — parametric OpenSCAD enclosure, fits any 220 × 220 mm bed.
* **Custom voice clips** — convert any `.wav`/`.mp3`/`.m4a` recording into ESP32 flash audio with one script.

![Talking Dog Button Box](docs/renders/hero_render.png)

## Demo

| In Action | Assembled Box |
|---|---|
| ![Dog pressing a button](docs/photos/dog_demo.gif)<br>[Watch with sound](docs/photos/dog_demo.mp4) | ![Finished box](docs/photos/hero.jpg) |

## Enclosure

| Exploded | Interior | Bottom Plate | Underside |
|---|---|---|---|
| ![Exploded view](docs/renders/exploded_view.png) | ![Body interior](docs/renders/body_interior.png) | ![Bottom interior](docs/renders/bottom_interior.png) | ![Bottom underside](docs/renders/bottom_underside.png) |

* Parametric OpenSCAD model generated with Claude Opus 5.5 in [`cad/dog_button_box.scad`](cad/dog_button_box.scad) (60 mm dome or 30 mm Sanwa buttons, `45 × 31 mm` or round `40 / 50 mm` speaker, M3 screws / M3 inserts / M4 screws).
* 5 mm top plate with 7 internal pillars and ribs to take heavy paw hits.
* Thinned `2 mm` window over the speaker grille for better volume.
* Recessed zip-tie channels under the bottom plate (nothing sticks out), USB cable strain-relief anchor, 5 anti-slip pad recesses, and 2 ballast wells for steel washers.
* Ready-to-slice STLs are in [`cad/stl/`](cad/stl/).

## Wiring

![Wiring Diagram](docs/wiring_diagram.svg)

Each button uses two adjacent ESP32 GPIOs (one `INPUT_PULLUP`, one driven `LOW` as ground) so you don't need a breadboard or a GND splitter.

Full parts list, print settings, wiring, and assembly steps: **[`docs/TUTORIAL.md`](docs/TUTORIAL.md)**.

## Quick Start

```bash
# 1. (Optional) Rebuild STLs and renders from OpenSCAD
./cad/build.sh all

# 2. (Optional) Replace the audio clips with your own WAV/MP3/M4A files
python3 scripts/wav_to_header.py \
  --clip sound_carton=audio/carton.wav \
  --clip sound_hungry=audio/hungry.wav \
  --clip sound_walk=audio/walk.wav \
  --clip sound_gowee=audio/gowee.wav

# 3. Flash the ESP32 with PlatformIO
cd firmware
pio run -t upload
pio device monitor -b 115200
```

## Files

```text
talking-dog-button-box/
├── README.md
├── LICENSE                       # MIT
├── .env.example                  # Optional ElevenLabs API key
├── audio/                        # 4 sample WAV clips (16 kHz mono)
├── cad/
│   ├── dog_button_box.scad       # Parametric OpenSCAD model
│   ├── build.sh                  # Exports STLs + renders
│   └── stl/                      # body.stl, body_sanwa30.stl, bottom_plate.stl, fit_test.stl
├── docs/
│   ├── TUTORIAL.md               # Step-by-step build guide & BOM
│   ├── wiring_diagram.svg        # Wiring diagram
│   ├── renders/                  # 3D renders
│   └── photos/                   # Build photos & demo video/GIF
├── firmware/
│   ├── platformio.ini
│   └── src/                      # main.cpp + sounds.h
└── scripts/
    ├── wav_to_header.py          # Audio files -> firmware/src/sounds.h
    └── generate_elevenlabs.py    # Optional ElevenLabs TTS helper
```

## License

[MIT](LICENSE)
