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
  in Harness.run () end
end
