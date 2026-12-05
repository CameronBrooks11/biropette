set shell := ["bash", "-euo", "pipefail", "-c"]

# OpenSCAD 2021.01 is the oldest release the models must render on.
# OPENSCAD_CHANNEL is for an `openscad` wrapper that switches between a
# stable 2021.01 and a nightly build; a plain install ignores it.
export OPENSCAD_CHANNEL := env("OPENSCAD_CHANNEL", "stable")

# Every v0 file that draws. Files not listed here must not emit geometry.
entries := "cad/v0/pipette.scad cad/v0/pipette-rack.scad"

# The registered pipette sizes, each derived and reported by cad/main.scad.
sizes := "P200 P1000"

# Printed seal-rig parts and their gland variants (cad/parts/seal_rig.scad).
rig_parts := "rig_body rig_cap"
rig_variants := "axial radial"

[private]
default:
    @just --list

[doc("Render every entry and derive every size, failing on any OpenSCAD warning (the CI gate)")]
check:
    scripts/render.sh csg build/check {{ entries }}
    for s in {{ sizes }}; do scripts/render.sh echo build/check -D "size=\"$s\"" cad/main.scad; done
    for s in {{ sizes }}; do for v in {{ rig_variants }}; do for p in {{ rig_parts }} rig_assembly; do \
        scripts/render.sh csg build/check -D "size=\"$s\"" -D "rig_variant=\"$v\"" -D "part=\"$p\"" cad/main.scad; \
    done; done; done

[doc("Export every entry and printed part to STL and require a manifold mesh (about 1 min)")]
test:
    scripts/render.sh stl build/stl {{ entries }}
    for s in {{ sizes }}; do for v in {{ rig_variants }}; do for p in {{ rig_parts }}; do \
        scripts/render.sh stl build/stl -D "size=\"$s\"" -D "rig_variant=\"$v\"" -D "part=\"$p\"" cad/main.scad; \
    done; done; done

[doc("Export every printed part to build/print/<size>-<part>-<variant>.stl, checked like just test")]
print:
    for s in {{ sizes }}; do for v in {{ rig_variants }}; do for p in {{ rig_parts }}; do \
        scripts/render.sh stl build/print/raw -D "size=\"$s\"" -D "rig_variant=\"$v\"" -D "part=\"$p\"" cad/main.scad; \
        cp "build/print/raw/main-size__${s}_-rig_variant__${v}_-part__${p}_.stl" "build/print/${s}-${p//_/-}-${v}.stl"; \
    done; done; done
    @ls -l build/print/*.stl

[doc("Export the v0 pipette's parts A to G and the rack's two pieces to build/print/v0/, checked like just test")]
print-v0:
    #!/usr/bin/env bash
    set -euo pipefail
    raw=build/print/v0/raw
    for p in A B C D E F G; do
        defs=()
        for q in A B C D E F G; do [ "$q" = "$p" ] && v=true || v=false; defs+=(-D "show_part$q=$v"); done
        scripts/render.sh stl "$raw/part$p" "${defs[@]}" cad/v0/pipette.scad
        cp "$raw/part$p"/pipette*.stl "build/print/v0/part${p}_v0.stl"
    done
    scripts/render.sh stl "$raw/top-beam" -D show_top_beam=true -D show_side_support=false cad/v0/pipette-rack.scad
    cp "$raw/top-beam"/pipette-rack*.stl build/print/v0/pipette-rack-top-beam.stl
    scripts/render.sh stl "$raw/side-support" -D show_top_beam=false -D show_side_support=true cad/v0/pipette-rack.scad
    cp "$raw/side-support"/pipette-rack*.stl build/print/v0/pipette-rack-side-support.stl
    ls -l build/print/v0/*.stl

[doc("Print the derived figures, the parts to buy and the open items for one size")]
report size="P200":
    scripts/render.sh echo build/report -D 'size="{{ size }}"' cad/main.scad
    @sed 's/^ECHO: "//; s/"$//' build/report/main-size__{{ size }}_.echo

[doc("Print the OpenSCAD version this justfile will use")]
version:
    openscad --version
