structure Tests =
struct
  open Harness
  structure P = Proj
  fun run () =
  let
    val () = section "EPSG:3857 reference"
    val (x, y) = P.webMercatorForward { lat = 0.0, lon = 0.0 }
    val () = checkReal "origin" (0.0, x)
    val () = checkReal "origin y" (0.0, y)
    val (x2, _) = P.webMercatorForward { lat = 0.0, lon = 1.0 }
    val () = checkRealTol 1.0 "1 degree lon meters" (111319.49079327357, x2)
    val p = P.webMercatorInverse (x2, 0.0)
    val () = checkRealTol 1E~6 "round-trip lon" (1.0, #lon p)

    val () = section "equirectangular"
    val (ex, ey) = P.equirectForward { lat = 0.0, lon = 0.0 }
    val () = checkReal "equirect origin x" (0.0, ex)
    val () = checkReal "equirect origin y" (0.0, ey)
    val (ex1, _) = P.equirectForward { lat = 0.0, lon = 1.0 }
    val () = checkRealTol 1.0 "equirect 1 deg lon" (111319.49079327357, ex1)
    val (_, ey1) = P.equirectForward { lat = 1.0, lon = 0.0 }
    val () = checkRealTol 1.0 "equirect 1 deg lat (linear)" (111319.49079327357, ey1)
    (* unlike Mercator, latitude is linear: 2 deg lat = exactly 2x *)
    val (_, ey2) = P.equirectForward { lat = 2.0, lon = 0.0 }
    val () = checkRealTol 1E~3 "equirect lat linear" (2.0 * ey1, ey2)
    val ep = P.equirectInverse (ex1, ey1)
    val () = checkRealTol 1E~6 "equirect round-trip lon" (1.0, #lon ep)
    val () = checkRealTol 1E~6 "equirect round-trip lat" (1.0, #lat ep)

    val () = section "projection dispatch"
    val () = checkRealTol 1E~6 "forward WebMercator = webMercatorForward x"
               (#1 (P.webMercatorForward { lat = 10.0, lon = 20.0 }),
                #1 (P.forward P.WebMercator { lat = 10.0, lon = 20.0 }))
    val () = checkRealTol 1E~6 "forward Equirectangular = equirectForward y"
               (#2 (P.equirectForward { lat = 10.0, lon = 20.0 }),
                #2 (P.forward P.Equirectangular { lat = 10.0, lon = 20.0 }))
    val ip = P.inverse P.Equirectangular (ex1, ey1)
    val () = checkRealTol 1E~6 "inverse dispatch lon" (1.0, #lon ip)

    val () = section "radius"
    val () = checkRealTol 0.1 "WGS84 semi-major axis" (6378137.0, P.radius)

    val () = section "Web Mercator at the equator, the clip edge and NaN"
    fun yAt lat = #2 (P.webMercatorForward { lat = lat, lon = 0.0 })
    val edge = Math.pi * P.radius
    val nan = 0.0 / 0.0
    val () = check "equator is exactly 0" (Real.== (yAt 0.0, 0.0))
    val () = check "exactly odd in latitude"
               (List.all (fn d => Real.== (yAt d, ~ (yAt (~d))))
                         [0.001, 1.0, 10.0, 45.0, 51.5074, 80.0, 85.0, 89.0])
    val () = checkRealTol 1E~3 "lat 10" (1118889.975, yAt 10.0)
    val () = check "lat 90 is exactly pi R" (Real.== (yAt 90.0, edge))
    val () = check "lat -90 is exactly -pi R" (Real.== (yAt ~90.0, ~edge))
    val () = check "never outside the square"
               (List.all (fn d => Real.abs (yAt d) <= edge)
                         [85.05112877, 85.0511287798, 85.05112878, 85.05112879, ~85.05112878, ~85.06])
    val () = checkRealTol 1E~9 "maxLatitude" (85.0511287798066, P.maxLatitude)
    val () = checkRealTol 1E~9 "edge maps back to maxLatitude"
               (P.maxLatitude, #lat (P.webMercatorInverse (0.0, edge)))
    val () = check "NaN latitude gives NaN y" (Real.isNan (yAt nan))
    val () = check "NaN latitude through dispatch"
               (Real.isNan (#2 (P.forward P.WebMercator { lat = nan, lon = 0.0 })))
  in Harness.run () end
end
