# sml-proj

[![CI](https://github.com/sjqtentacles/sml-proj/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-proj/actions/workflows/ci.yml)

Cartographic projections for Standard ML. Implements **Web Mercator**
(EPSG:3857) — the projection used by Google Maps, OpenStreetMap, and most web
tile services — and **equirectangular / Plate Carrée**, behind a small
`projection` type for runtime selection.

## API

```sml
type point = { lat : real, lon : real }   (* degrees; -90..90 lat, -180..180 lon *)

(* Web Mercator (EPSG:3857) *)
val webMercatorForward : point -> real * real
val webMercatorInverse : real * real -> point

(* Equirectangular / Plate Carrée (standard parallel 0): x = R*lon, y = R*lat *)
val equirectForward : point -> real * real
val equirectInverse : real * real -> point

(* Runtime-selectable projection *)
datatype projection = WebMercator | Equirectangular
val forward : projection -> point -> real * real
val inverse : projection -> real * real -> point

val radius : real   (* WGS84 semi-major axis, metres *)
```

```sml
(* Forward: geographic (lat/lon in degrees) -> projected (metres) *)
val (x, y) = Proj.webMercatorForward { lat = 51.5074, lon = ~0.1278 }
val pt = Proj.webMercatorInverse (x, y)

(* Equirectangular latitude is linear (unlike Mercator) *)
Proj.equirectForward { lat = 1.0, lon = 0.0 }   (* (_, ~111319.49) *)

(* Pick a projection at runtime *)
Proj.forward Proj.Equirectangular { lat = 10.0, lon = 20.0 }
```

## Known limitations

- **Polar regions**: Web Mercator clamps `|lat|` to `85.051129°` (the standard
  Web Mercator clip latitude); equirectangular has no such limit.
- **WGS-84 sphere only**: no datum shifts, no ellipsoidal corrections; both
  projections use the spherical radius `Proj.radius`.
- Only Web Mercator and equirectangular are provided; other EPSG projections
  (UTM, Lambert, etc.) are not yet implemented.
- Floating-point round-trip error is typically < 1 mm at equatorial scales.

## Installing with smlpkg

```sh
smlpkg add github.com/sjqtentacles/sml-proj
smlpkg sync
```

Reference from your `.mlb`:

```
lib/github.com/sjqtentacles/sml-proj/proj.mlb
```

## Building and testing

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make clean
```

## Project layout

```
sml.pkg
Makefile
lib/github.com/sjqtentacles/sml-proj/
  proj.sig     PROJ signature
  proj.sml     Web Mercator + equirectangular forward/inverse
  proj.mlb
test/
  test.sml     round-trip, known-coordinate, projection dispatch
```

## License

MIT. See [LICENSE](LICENSE).
