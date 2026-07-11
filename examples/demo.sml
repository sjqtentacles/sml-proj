(* demo.sml - Web Mercator and equirectangular map projections: forward and
   inverse transforms for a real-world coordinate (London), Mercator's
   latitude-dependent y-scale versus equirectangular's linear one, runtime
   projection dispatch, and the WGS84 sphere radius. Deterministic: identical
   output on every run and both compilers. *)

structure P = Proj

fun fmtR n r =
  let val r = if Real.== (r, 0.0) then 0.0 else r
  in Real.fmt (StringCvt.FIX (SOME n)) r end

fun showXY (x, y) = "(" ^ fmtR 3 x ^ ", " ^ fmtR 3 y ^ ")"
fun showPt ({ lat, lon } : P.point) = "(lat " ^ fmtR 6 lat ^ ", lon " ^ fmtR 6 lon ^ ")"

val london = { lat = 51.5074, lon = ~0.1278 }

val () = print "Web Mercator (EPSG:3857), London (51.5074, -0.1278):\n"
val (mx, my) = P.webMercatorForward london
val () = print ("  forward             = " ^ showXY (mx, my) ^ "\n")
val () = print ("  inverse round-trip  = " ^ showPt (P.webMercatorInverse (mx, my)) ^ "\n")

val () = print "\nEquirectangular (Plate Carree), same point:\n"
val (ex, ey) = P.equirectForward london
val () = print ("  forward             = " ^ showXY (ex, ey) ^ "\n")
val () = print ("  inverse round-trip  = " ^ showPt (P.equirectInverse (ex, ey)) ^ "\n")

val () = print "\nEquirectangular latitude is linear (unlike Mercator's):\n"
val (_, y1) = P.equirectForward { lat = 1.0, lon = 0.0 }
val (_, y2) = P.equirectForward { lat = 2.0, lon = 0.0 }
val () = print ("  y(1 deg) = " ^ fmtR 3 y1 ^ ", y(2 deg) = " ^ fmtR 3 y2
                ^ ", ratio = " ^ fmtR 6 (y2 / y1) ^ "\n")

val () = print "\nRuntime projection dispatch (datatype-selected):\n"
val () = print ("  forward WebMercator = " ^ showXY (P.forward P.WebMercator london) ^ "\n")
val () = print ("  inverse Equirect    = " ^ showPt (P.inverse P.Equirectangular (ex, ey)) ^ "\n")

val () = print ("\nWGS84 semi-major axis (radius) = " ^ fmtR 1 P.radius ^ " m\n")
