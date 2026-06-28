# sml-tides

Zero-dependency Standard ML library for harmonic tidal analysis.

## Overview

`sml-tides` provides utilities for computing tidal heights using harmonic
constituent superposition, generating time series, and detecting tidal extrema
(high and low waters).

## API

```sml
(* Tidal height at time t hours from reference epoch *)
val height : {constituents: constituent list, z0: real, hours: real} -> real

(* Generate (time, height) time series *)
val series : {constituents: constituent list, z0: real,
              fromHr: real, toHr: real, stepHr: real} -> (real * real) list

(* Find local extrema in a time series *)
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

## License

MIT
