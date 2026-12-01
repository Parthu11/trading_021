# Realtime performance

Measured on 1 December 2026 in Flutter 3.50.1 profile mode on an Android 17 API 37 x86-64 emulator. The 60 Hz viewport used 900 × 1680 pixels at 420 dpi. The host was an Intel Core i7-8850H with an AMD Radeon Pro 560X. The default Android renderer used Impeller over OpenGL ES.

The harness seeded the ten watchlist entries and all ten holdings through the trading repository in an isolated in-memory SQLite database. Each window lasted at least 31 seconds and included 43 scroll gestures. The runner adjusted the ticket quantity and placed a simulated buy after each ticket window. Flutter `FrameTiming` provided build and raster durations. A stage went over budget when build or raster took longer than one display interval (16.67 ms). Total-span counts include elapsed time between vsync start and raster completion.

## Default renderer

| Screen | Rate | Seconds | Ticks/s | Frames | Build p95 ms | Raster p95 ms | Stage over budget | Span over budget |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Watchlists | Normal | 31.66 | 9.95 | 1480 | 2.97 | 33.33 | 749 | 1452 |
| Market | Normal | 31.10 | 10.00 | 1785 | 2.21 | 19.85 | 646 | 1785 |
| Holdings | Normal | 31.33 | 9.99 | 1777 | 3.17 | 19.73 | 388 | 1182 |
| Ticket | Normal | 31.25 | 10.02 | 1689 | 1.53 | 9.80 | 36 | 88 |
| Watchlists | Stress | 31.25 | 62.33 | 1861 | 2.18 | 18.08 | 357 | 1319 |
| Market | Stress | 31.06 | 62.26 | 1852 | 2.75 | 18.57 | 545 | 1852 |
| Holdings | Stress | 31.13 | 62.07 | 1848 | 3.58 | 17.73 | 217 | 764 |
| Ticket | Stress | 31.12 | 62.28 | 1697 | 1.84 | 17.09 | 107 | 329 |

The production scheduler averages about 10 total ticks/s in Normal and delivered 62.07–62.33 ticks/s in Stress. Its cyclic stock order gave every stock at least about 6.20 ticks/s during the stress windows. Holdings registered 57 sort-order changes in Normal and 84 in Stress.

The initial normal-rate capture identified extra repaint work. The final app limits motion feedback to Market and applies a 130 ms fixed highlight. The animation requests a rebuild at expiration, and the slivers avoid duplicate row repaint boundaries. Normal p95 build time fell from 5.01 to 2.97 ms for Watchlists and from 3.97 to 2.21 ms for Market on these captures.

The default-renderer stress samples had p95 raster times of 17.09–18.57 ms. The emulator exceeded its frame budget during parts of the run. Android displayed a System UI ANR after the eight windows, and the runner stalled during cleanup. The table uses the eight timing records already emitted into the device log. Physical-device smoothness remains unverified.

## Alternate Android renderer

A repeat with `--no-enable-impeller` passed the profile test and exported all eight windows. It ran on the same AVD after a guest restart. The teardown now disposes the provider scope before closing SQLite.

| Screen | Rate | Seconds | Ticks/s | Frames | Build p95 ms | Raster p95 ms | Stage over budget | Span over budget |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Watchlists | Normal | 31.60 | 9.94 | 1417 | 4.99 | 32.74 | 562 | 1267 |
| Market | Normal | 31.69 | 9.91 | 1664 | 6.06 | 25.58 | 609 | 1643 |
| Holdings | Normal | 31.34 | 9.83 | 1579 | 6.15 | 24.02 | 308 | 795 |
| Ticket | Normal | 31.34 | 9.99 | 1685 | 1.94 | 19.09 | 158 | 395 |
| Watchlists | Stress | 31.20 | 62.15 | 1850 | 1.99 | 17.95 | 345 | 1379 |
| Market | Stress | 31.48 | 61.81 | 1868 | 2.53 | 18.35 | 487 | 1868 |
| Holdings | Stress | 31.25 | 62.21 | 1851 | 3.30 | 18.02 | 340 | 1454 |
| Ticket | Stress | 31.27 | 61.51 | 1674 | 1.79 | 22.55 | 277 | 742 |

Stress stayed between 61.51 and 62.21 total ticks/s. Holdings changed sort order 179 times in the stress window. Raster p95 exceeded the emulator budget on each stress screen with this renderer as well. The app keeps Flutter's default renderer.

## Specification revalidation

The updated profile harness measures each ticket through submission and the visible receipt. The first revalidation attempt showed severe emulator stalls and stopped after a normal Watchlists sample of 3.86 ticks/s. During diagnosis macOS reported `CPU_Speed_Limit=25`. The repeat after the host restarted reused the compiled APK with `--no-enable-impeller` and exported all eight windows on the 60 Hz Android 17 x86-64 emulator. The host reported `CPU_Speed_Limit=53` during installation.

| Screen | Rate | Seconds | Ticks/s | Frames | Build p95 ms | Raster p95 ms | Stage over budget | Span over budget |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Watchlists | Normal | 31.56 | 9.57 | 585 | 14.90 | 86.54 | 515 | 582 |
| Market | Normal | 31.34 | 9.67 | 803 | 15.17 | 65.56 | 616 | 798 |
| Holdings | Normal | 31.66 | 9.95 | 1094 | 11.13 | 46.74 | 696 | 1075 |
| Ticket | Normal | 31.78 | 9.97 | 1016 | 9.88 | 45.59 | 639 | 975 |
| Watchlists | Stress | 31.38 | 46.24 | 995 | 12.74 | 42.49 | 678 | 993 |
| Market | Stress | 31.49 | 53.41 | 1380 | 10.32 | 33.43 | 634 | 1369 |
| Holdings | Stress | 31.50 | 61.24 | 1773 | 5.72 | 20.79 | 386 | 1652 |
| Ticket | Stress | 31.32 | 58.52 | 1433 | 5.48 | 30.02 | 484 | 1230 |

The Stress throughput range was 46.24–61.24 ticks/s. Watchlists missed the 50 ticks/s target in this rerun. Every window recorded frames over the 16.67 ms budget. The harness observed the receipt 176 ms after the submit tap in Normal and 101 ms in Stress. These are input-to-visible-confirmation samples from the emulated in-memory fixture. Physical-device smoothness remains unverified.

## Reproduce

Use a viewport small enough for all four screens to scroll. The measured AVD used the following commands. The viewport override is only needed when reproducing this benchmark on an emulator with a larger viewport.

```sh
adb -s <emulator-id> shell wm size 900x1680
flutter drive --profile -d <emulator-id> \
  --driver=test_driver/profile_driver.dart \
  --target=integration_test/profile_scenario.dart
adb -s <emulator-id> shell wm size reset
```

The driver writes `build/profile/market_metrics.json` on completion and emits each window in the log with the `021_PROFILE` prefix. The recording script shows how to switch to Stress during a manual walkthrough. For device profiling guidance, see the [Flutter performance guide](https://docs.flutter.dev/perf/ui-performance).
