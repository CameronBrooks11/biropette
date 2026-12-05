# v0: the original Biropette (frozen)

The 2014 Biropette by Tom Baden ("PIPETTE v16" and "PIPETTE RACK v1"),
tidied in 2025.

- Pipette: <https://www.thingiverse.com/thing:255519>
- Rack: <https://www.thingiverse.com/thing:257254>
- Guide: `docs/v0/`

It is licensed CC BY-SA 4.0 (`LICENSES/CC-BY-SA-4.0.txt`), as the originals
are. The 2025 changes are listed in `LICENSING.md`.

It is kept for attribution and comparison and is not edited. `just check`
still renders it, so that it stays usable. v1 replaces the mechanism; see
`docs/design.md` §2.

## Printing

`just print-v0` exports one STL per piece to `build/print/v0/`: parts A to G
of the pipette, and the rack's top beam and side support.

The first set was printed on a Prusa i3 MK3S in PrusaSlicer 2.9.1:

- **Pipette:**
  - 0.4 mm nozzle, profile 0.15mm QUALITY @MK3;
  - Prusa PETG at 240 °C, bed 90 °C;
  - 0.15 mm layers, 2 perimeters, 5 bottom and 6 top solid layers;
  - 15 % gyroid infill, no supports.
- **Rack:**
  - 0.8 mm nozzle, profile 0.40mm QUALITY @0.8 nozzle;
  - Prusa PETG at 250 °C, bed 90 °C;
  - 0.4 mm layers, 3 perimeters, 3 bottom and 4 top solid layers;
  - 25 % adaptive cubic infill, no supports.
