signature TIDES =
sig
  type constituent = {
    name       : string,
    amp        : real,
    phaseDeg   : real,
    speedDegHr : real
  }

  val m2Speed : real
  val s2Speed : real
  val n2Speed : real
  val k1Speed : real
  val o1Speed : real

  val height : {constituents: constituent list, z0: real, hours: real} -> real

  (* Raised by `series` on a step or bound it cannot sample with. *)
  exception Invalid of string

  (* Samples at fromHr + i * stepHr (i = 0, 1, ...) up to and including toHr;
     no sample is later than toHr, and the list is empty when fromHr > toHr.
     Raises `Invalid` unless stepHr > 0 and all three arguments are finite, or
     when the range holds more than 2^31 - 2 steps. *)
  val series : {constituents: constituent list, z0: real,
                fromHr: real, toHr: real, stepHr: real} -> (real * real) list

  (* Local highs and lows, at sample resolution. A run of equal heights counts
     as one point, reported at its first sample, and only when the samples on
     both sides of the run lie on the same side of it. The first and last
     samples (and a flat run reaching either end) are never reported. *)
  val extrema : (real * real) list -> {highs: (real * real) list, lows: (real * real) list}
end
