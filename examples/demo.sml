(* demo.sml - predict tidal height from a small harmonic constituent set,
   sample a 24h series, and find its extrema. Reals are printed with a
   forced-decimal formatter (Real.fmt FIX, negative zero normalized) rather
   than Real.toString, so output is byte-identical under MLton and Poly/ML. *)

structure Td = Tides

fun fmt d x =
  let val x' = if Real.== (x, 0.0) then 0.0 else x  (* normalize ~0.0 to 0.0 *)
  in Real.fmt (StringCvt.FIX (SOME d)) x' end

val constituents = [
  {name = "M2", amp = 1.2, phaseDeg = 45.0,  speedDegHr = Td.m2Speed},
  {name = "S2", amp = 0.4, phaseDeg = 90.0,  speedDegHr = Td.s2Speed},
  {name = "K1", amp = 0.3, phaseDeg = 10.0,  speedDegHr = Td.k1Speed},
  {name = "O1", amp = 0.2, phaseDeg = 200.0, speedDegHr = Td.o1Speed}
] : Td.constituent list

val () = print "=== sml-tides demo ===\n\n"

val () = print "-- constituent speeds (deg/hr) --\n"
val () = print ("  M2=" ^ fmt 4 Td.m2Speed ^ "  S2=" ^ fmt 4 Td.s2Speed
                ^ "  N2=" ^ fmt 4 Td.n2Speed ^ "  K1=" ^ fmt 4 Td.k1Speed
                ^ "  O1=" ^ fmt 4 Td.o1Speed ^ "\n")

val () = print "\n-- predicted height at fixed hours (z0 = 2.0 m) --\n"
val () = List.app
  (fn h => print ("  t=" ^ fmt 1 h ^ "h  height="
                  ^ fmt 4 (Td.height {constituents = constituents, z0 = 2.0, hours = h})
                  ^ " m\n"))
  [0.0, 3.0, 6.0, 9.0, 12.0]

val () = print "\n-- 24h series (step 1h) and its extrema --\n"
val series = Td.series {constituents = constituents, z0 = 2.0,
                        fromHr = 0.0, toHr = 24.0, stepHr = 1.0}
val () = print ("  samples = " ^ Int.toString (List.length series) ^ "\n")

val ex = Td.extrema series
fun printPts label pts =
  print ("  " ^ label ^ " = ["
        ^ String.concatWith ", "
            (List.map (fn (t, h) => "(" ^ fmt 1 t ^ "h," ^ fmt 4 h ^ "m)") pts)
        ^ "]\n")
val () = printPts "highs" (#highs ex)
val () = printPts "lows " (#lows ex)
