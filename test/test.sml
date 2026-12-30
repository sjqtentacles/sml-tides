structure Tests =
struct
  open Harness
  fun close name e a eps = check name (Real.abs (e - a) <= eps)

  fun run () =
    let
      val m2 : Tides.constituent =
        {name = "M2", amp = 1.0, phaseDeg = 0.0, speedDegHr = Tides.m2Speed}
      val z0 = 0.0

      val () = section "height formula"
      val h0 = Tides.height {constituents = [m2], z0 = z0, hours = 0.0}
      val () = close "M2 at t=0" 1.0 h0 1.0e~12
      val halfPeriod = 180.0 / Tides.m2Speed
      val hHalf = Tides.height {constituents = [m2], z0 = z0, hours = halfPeriod}
      val () = close "M2 at T/2" (~1.0) hHalf 1.0e~9

      val () = section "superposition"
      val s2 : Tides.constituent =
        {name = "S2", amp = 0.5, phaseDeg = 0.0, speedDegHr = Tides.s2Speed}
      val both   = Tides.height {constituents = [m2, s2], z0 = z0, hours = 0.0}
      val m2only = Tides.height {constituents = [m2],      z0 = z0, hours = 0.0}
      val s2only = Tides.height {constituents = [s2],      z0 = z0, hours = 0.0}
      val () = close "superposition" (m2only + s2only) both 1.0e~12

      val () = section "extrema"
      val period = 360.0 / Tides.m2Speed
      val pts = Tides.series {constituents = [m2], z0 = z0,
                               fromHr = 0.0, toHr = 3.0 * period, stepHr = 0.1}
      val {highs, lows} = Tides.extrema pts
      val () = check "3 M2 periods have >= 2 highs" (List.length highs >= 2)
      val () = check "3 M2 periods have >= 2 lows"  (List.length lows  >= 2)

      val () = section "series length"
      val s = Tides.series {constituents = [m2], z0 = z0,
                             fromHr = 0.0, toHr = 10.0, stepHr = 1.0}
      val () = checkInt "series length 11" (11, List.length s)

      fun sampled (from, to, step) =
        Tides.series {constituents = [], z0 = z0,
                      fromHr = from, toHr = to, stepHr = step}
      fun invalid args =
        (ignore (sampled args); false) handle Tides.Invalid _ => true
      val nan = 0.0 / 0.0
      val inf = 1.0 / 0.0

      val () = section "series rejects steps and bounds it cannot sample"
      val () = check "zero step" (invalid (0.0, 1.0, 0.0))
      val () = check "negative step" (invalid (0.0, 1.0, ~1.0))
      val () = check "negative step, descending range" (invalid (10.0, 0.0, ~1.0))
      val () = check "NaN step" (invalid (0.0, 1.0, nan))
      val () = check "infinite step" (invalid (0.0, 1.0, inf))
      val () = check "NaN bounds"
                 (invalid (nan, 1.0, 1.0) andalso invalid (0.0, nan, 1.0))
      val () = check "infinite bound" (invalid (0.0, inf, 1.0))
      val () = check "too many samples" (invalid (0.0, 1.0, 1.0e~300))
      val () = checkInt "fromHr > toHr is empty"
                 (0, List.length (sampled (1.0, 0.0, 1.0)))
      val () = checkInt "fromHr = toHr is one sample"
                 (1, List.length (sampled (2.0, 2.0, 1.0)))

      val () = section "series sample times"
      val short = sampled (0.0, 23.9999, 6.0)
      val () = checkInt "no sample past toHr" (4, List.length short)
      val () = close "last sample before toHr" 18.0 (#1 (List.last short)) 0.0
      val tenths = sampled (0.0, 1.0, 0.1)
      val () = checkInt "tenths: 11 samples" (11, List.length tenths)
      val () = close "tenths: last is exactly toHr" 1.0 (#1 (List.last tenths)) 0.0
      val year = sampled (0.0, 8760.0, 0.1)
      val () = checkInt "a year of tenths" (87601, List.length year)
      val () = close "no drift over a year" 8760.0 (#1 (List.last year)) 0.0
      val () = checkInt "fine series keeps the sample at toHr"
                 (8760001, List.length (sampled (0.0, 8760.0, 0.001)))
      val () = checkInt "last sample kept at a large hour count"
                 (1447, List.length (sampled (1100000.61, 1100024.71, 1.0 / 60.0)))
      val () = checkInt "last sample kept at a large negative hour count"
                 (1447, List.length (sampled (~1100024.71, ~1100000.61, 1.0 / 60.0)))
      val () = check "3 * 0.1 does not pass 0.3"
                 (List.all (fn (t, _) => t <= 0.3) (sampled (0.0, 0.3, 0.1)))

      val () = section "extrema on flat runs"
      fun found hs =
        let
          val pts = ListPair.zip (List.tabulate (List.length hs, Real.fromInt), hs)
          val {highs, lows} = Tides.extrema pts
          fun times ps =
            String.concatWith "," (List.map (fn (t, _) => Int.toString (Real.round t)) ps)
        in "H" ^ times highs ^ " L" ^ times lows end
      val () = checkString "rising shelf" ("H L", found [0.0, 1.0, 1.0, 2.0])
      val () = checkString "falling shelf" ("H L", found [2.0, 1.0, 1.0, 0.0])
      val () = checkString "flat high, first sample"
                 ("H1 L", found [0.0, 1.0, 1.0, 1.0, 0.0])
      val () = checkString "flat low, first sample"
                 ("H L1", found [2.0, 1.0, 1.0, 2.0])
      val () = checkString "flat runs at the ends"
                 ("H L", found [1.0, 1.0, 2.0, 2.0])
      val () = checkString "flat start then a high" ("H2 L", found [1.0, 1.0, 2.0, 0.0])
      val () = checkString "single-sample extrema"
                 ("H1 L2", found [0.0, 2.0, 1.0, 3.0])
      val () = checkString "constant" ("H L", found [1.0, 1.0, 1.0, 1.0])
      val () = checkString "fewer than three samples"
                 ("H LH LH L", found [] ^ found [1.0] ^ found [1.0, 2.0])
    in
      Harness.run ()
    end
end
