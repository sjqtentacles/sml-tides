# sml-tides

[![CI](https://github.com/sjqtentacles/sml-tides/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-tides/actions/workflows/ci.yml)

Zero-dependency Standard ML library for harmonic tidal analysis.

## Overview

`sml-tides` provides utilities for computing tidal heights using harmonic
constituent superposition, generating time series, and detecting tidal extrema
(high and low waters).

## API

```sml
(* Tidal height at time t hours from reference epoch *)
val height : {constituents: constituent list, z0: real, hours: real} -> real

(* Generate (time, height) time series: samples at fromHr + i * stepHr, none
   later than toHr, [] when fromHr > toHr. Raises Invalid unless stepHr > 0 and
   all three arguments are finite. *)
exception Invalid of string
val series : {constituents: constituent list, z0: real,
              fromHr: real, toHr: real, stepHr: real} -> (real * real) list

(* Find local extrema in a time series. A run of equal heights is one point,
   reported at its first sample; a shelf on a rising or falling limb is not an
   extremum, and the first and last samples are never reported. *)
val extrema : (real * real) list -> {highs: (real * real) list, lows: (real * real) list}
```

Pre-defined angular speeds (degrees/hour) for the five principal constituents:
`m2Speed`, `s2Speed`, `n2Speed`, `k1Speed`, `o1Speed`.

## Formula

```
h(t) = z0 + Σ_i amp_i · cos(speed_i · t − phase_i)
```

where `speed_i` and `phase_i` are in degrees and `t` is in hours.

## Building

```
make all-tests   # builds and runs under both MLton and Poly/ML
```

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
predicts tidal height from a small harmonic constituent set, samples a 24h
series, and finds its extrema (output is byte-identical under MLton and
Poly/ML):

```
=== sml-tides demo ===

-- constituent speeds (deg/hr) --
  M2=28.9841  S2=30.0000  N2=28.4397  K1=15.0411  O1=13.9430

-- predicted height at fixed hours (z0 = 2.0 m) --
  t=0.0h  height=2.9560 m
  t=3.0h  height=3.3522 m
  t=6.0h  height=1.2084 m
  t=9.0h  height=0.5072 m
  t=12.0h  height=2.5227 m

-- 24h series (step 1h) and its extrema --
  samples = 25
  highs = [(2.0h,3.5995m), (14.0h,3.4647m)]
  lows  = [(8.0h,0.3634m), (20.0h,0.6040m)]
```

## License

MIT
