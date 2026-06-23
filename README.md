# sml-proj

[![CI](https://github.com/sjqtentacles/sml-proj/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-proj/actions/workflows/ci.yml)

Cartographic projections for Standard ML. Currently implements **Web Mercator**
(EPSG:3857) — the projection used by Google Maps, OpenStreetMap, and most web
tile services.

## API sketch

```sml
(* Forward: geographic (lat/lon in degrees) → projected (metres) *)
val (x, y) = Proj.webMercatorForward { lat = 51.5074, lon = ~0.1278 }
(* x ≈ -14226.0,  y ≈ 6711545.0  (London, metres from equator/prime meridian) *)

(* Inverse: projected (metres) → geographic *)
val pt = Proj.webMercatorInverse (x, y)
(* pt = { lat ≈ 51.5074, lon ≈ -0.1278 } *)
```

## Types

```sml
type point = { lat : real, lon : real }   (* degrees; -90..90 lat, -180..180 lon *)
```

## Known limitations

- **Polar regions**: Web Mercator is undefined at latitudes ±90°; the
  implementation raises an exception for `|lat| >= 85.051129°` (the standard
  Web Mercator clip latitude).
- **WGS-84 only**: no datum shifts; assumes all coordinates are on WGS-84.
- No support for other EPSG projections (UTM, Lambert, etc.) — extend via
  additional substructures in future versions.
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
  proj.sml     Web Mercator forward/inverse
  proj.mlb
test/
  test.sml     round-trip and known-coordinate tests
```

## License

MIT. See [LICENSE](LICENSE).
