# Tulirb Changelog

## [1.1.1] - 2026-12-12

- Corrected the licence information. The gem is now declared as `MIT` and `LGPL-3.0-or-later`, because it bundles Tulip Indicators, which is licensed under the LGPL. The LGPL and GPL texts are now shipped in `licenses/tulipindicators`, and the README explains which licence covers what. No code has changed licence.

## [1.1.0] - 2026-12-12

- Dropped support for Ruby 2.7. Ruby 3.0 or newer is now required. Ruby 4.0 is now tested in CI.
- Fixed a segmentation fault when an element of `inputs` is not an array (e.g. `Tulirb.sma([nil], period: 2)`). A `TypeError` is raised instead.
- Fixed memory leaks in the C extension when a call raised (e.g. a `nil` in the inputs) or returned `nil` because the inputs were too short.
- Inputs of different sizes now raise an `ArgumentError`. Previously, longer inputs were silently truncated to the size of the first input.
- Options that are `NaN`, infinite or outside the integer range now raise an `ArgumentError`.
- Options that give an indicator a negative lookback now raise an `ArgumentError` instead of returning more values than the inputs hold (`Tulirb.zlema` with a `period` below 3).
- `Tulirb::INDICATORS_INFO` is now deeply frozen and includes the `output_names` of each indicator.
- Documented that indicator methods return `nil` when the inputs are too short, and fixed the EMA example in the README.
- [internal] Fixed the memory leak detection task, which could pass without running and could not see real leaks.
- [internal] Repaired the CI matrix, which failed before running any job.
- [internal] Added tests for invalid inputs and options.

## [1.0.0] - 2025-02-24

- Fix all compiler warnings in C extension and ensure there are no memory leaks.
- [internal] Added AddressSanitizer to detect memory leaks in the C extension.
- [internal] Added Dockerfile and docker-compose.yml to run tests in a Linux environment.

## [0.1.1] - 2024-01-22

- Fixed ArgumentError messages in C extension.
- [interna] Replace metaprogrammed Ruby wrapper methods with explicitly defined methods.
- [internal] Added tests for wrapper methods.

## [0.1.0] - 2023-12-31

- Initial release
