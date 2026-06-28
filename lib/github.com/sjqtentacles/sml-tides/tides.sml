structure Tides :> TIDES =
struct
  type constituent = {
    name       : string,
    amp        : real,
    phaseDeg   : real,
    speedDegHr : real
  }

  val m2Speed = 28.9841042
  val s2Speed = 30.0
  val n2Speed = 28.4397295
  val k1Speed = 15.0410686
  val o1Speed = 13.9430356

  val pi = Math.pi

  fun height {constituents, z0, hours} =
    let
      fun contrib {name=_, amp, phaseDeg, speedDegHr} =
        amp * Math.cos ((speedDegHr * hours - phaseDeg) * pi / 180.0)
    in
      z0 + List.foldl (fn (c, acc) => acc + contrib c) 0.0 constituents
    end

  fun series {constituents, z0, fromHr, toHr, stepHr} =
    let
      fun go t acc =
        if t > toHr + stepHr * 0.001 then List.rev acc
        else go (t + stepHr)
                ((t, height {constituents = constituents, z0 = z0, hours = t}) :: acc)
    in
      go fromHr []
    end

  fun extrema (pts : (real * real) list) =
    let
      fun classify ([] : (real * real) list) acc = acc
        | classify [_] acc = acc
        | classify [_, _] acc = acc
        | classify ((t0, h0) :: (t1, h1) :: (rest as (t2, h2) :: _)) (highs, lows) =
            let
              val _ = (t0, t2)
              val newAcc =
                if h1 > h0 andalso h1 >= h2 then ((t1, h1) :: highs, lows)
                else if h1 < h0 andalso h1 <= h2 then (highs, (t1, h1) :: lows)
                else (highs, lows)
            in
              classify ((t1, h1) :: rest) newAcc
            end
      val (hs, ls) = classify pts ([], [])
    in
      {highs = List.rev hs, lows = List.rev ls}
    end
end
