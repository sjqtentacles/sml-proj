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
  in Harness.run () end
end
