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

  val series : {constituents: constituent list, z0: real,
                fromHr: real, toHr: real, stepHr: real} -> (real * real) list

  val extrema : (real * real) list -> {highs: (real * real) list, lows: (real * real) list}
end
