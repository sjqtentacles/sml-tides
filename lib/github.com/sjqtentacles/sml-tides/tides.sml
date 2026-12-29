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

  exception Invalid of string

  fun series {constituents, z0, fromHr, toHr, stepHr} =
    if not (Real.isFinite fromHr andalso Real.isFinite toHr
            andalso Real.isFinite stepHr)
    then raise Invalid "series: fromHr, toHr and stepHr must be finite"
    else if stepHr <= 0.0 then raise Invalid "series: stepHr must be positive"
    else if fromHr > toHr then []
    else
      let
        val steps = (toHr - fromHr) / stepHr
        val () = if steps > 2147483646.0
                 then raise Invalid "series: too many samples" else ()
        (* The slack absorbs rounding in the bounds and in the quotient, so that
           a range meant to be a whole number of steps keeps its last sample,
           also at large hour counts (hours since 1900 pass a million). *)
        val slack = 1E~9 + steps * 1E~15
                    + (Real.abs fromHr + Real.abs toHr) / stepHr * 2.3E~16
        val n = Real.floor (steps + Real.min (slack, 0.001))
        fun sample i =
          let val t = Real.min (fromHr + Real.fromInt i * stepHr, toHr)
          in (t, height {constituents = constituents, z0 = z0, hours = t}) end
        fun go i acc = if i < 0 then acc else go (i - 1) (sample i :: acc)
      in
        go n []
      end

  fun extrema (pts : (real * real) list) =
    let
      (* h0 is the height before the run of equal heights that starts at
         (t1, h1); `skip` finds the first sample after that run. *)
      fun go (_, []) acc = acc
        | go (h0, (t1, h1) :: rest) (highs, lows) =
            let
              fun skip [] = []
                | skip (all as ((_, h : real) :: more)) =
                    if Real.== (h, h1) then skip more else all
            in
              case skip rest of
                [] => (highs, lows)
              | next as ((_, h2) :: _) =>
                  go (h1, next)
                    (if h1 > h0 andalso h1 > h2 then ((t1, h1) :: highs, lows)
                     else if h1 < h0 andalso h1 < h2 then (highs, (t1, h1) :: lows)
                     else (highs, lows))
            end
      val (hs, ls) =
        case pts of
          [] => ([], [])
        | (_, h) :: rest => go (h, rest) ([], [])
    in
      {highs = List.rev hs, lows = List.rev ls}
    end
end
