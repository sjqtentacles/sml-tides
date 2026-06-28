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
    in
      Harness.run ()
    end
end
