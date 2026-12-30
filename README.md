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
val maxLatitude : real   (* clip latitude, atan (sinh pi), degrees *)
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

- **Polar regions**: Web Mercator clamps `|lat|` to `Proj.maxLatitude`,
  about `85.051129°` (the standard Web Mercator clip latitude); equirectangular has no such limit.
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

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
forward/inverse-projects a real-world coordinate (London) under both Web
Mercator and equirectangular, shows Mercator's latitude-dependent y-scale
against equirectangular's linear one, and exercises the runtime `forward`/
`inverse` dispatch (output is byte-identical under MLton and Poly/ML):

```
Web Mercator (EPSG:3857), London (51.5074, -0.1278):
  forward             = (~14226.631, 6711542.476)
  inverse round-trip  = (lat 51.507400, lon ~0.127800)

Equirectangular (Plate Carree), same point:
  forward             = (~14226.631, 5733777.540)
  inverse round-trip  = (lat 51.507400, lon ~0.127800)

Equirectangular latitude is linear (unlike Mercator's):
  y(1 deg) = 111319.491, y(2 deg) = 222638.982, ratio = 2.000000

Runtime projection dispatch (datatype-selected):
  forward WebMercator = (~14226.631, 6711542.476)
  inverse Equirect    = (lat 51.507400, lon ~0.127800)

WGS84 semi-major axis (radius) = 6378137.0 m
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
