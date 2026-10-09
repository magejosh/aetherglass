# Effect integration checks

This historical effect integration record extends baseline `3cfdc568839c22a372273029e770b9428e60cc84`. Existing glass/capacity scripts, default resources, original demo and original regression file are unchanged. The approved MIT licensing draft is carried into this review copy separately; the main checkout and its staged licensing diff are preserved.

The received private source ZIP was verified against Git blob `4e78f88b63867d59a413eb51fe95856c7d39ec7f`, 521,031 bytes, SHA-256 `20a532e541bdf2eac8e303a531480307fb68734ed25fcc3c31e0c300d904884d`. It supplies the original effect visual design and moving-background example. Integration adds Resource change notifications, finite/nonnegative validation, original-shader fallback when disabled, and motion-aware updates.

## Windows results

Test engine: Godot `4.8.dev6.mono.official.8898c2b3d`; Compatibility renderer; Intel Iris Plus Graphics; OpenGL 3.3 Build 31.0.101.2145.

- Unchanged original regression: **53 checks, 0 failures**.
- Additive effect regression: **31 checks, 0 failures**.
- Received source native preview: **15 checks, 0 failures**, three captures.
- Integrated native preview: **23 checks, 0 failures**, six captures.
- Documentation configuration snippet: **3 assertions passed**.
- Edge light changed 15,791 sampled glass pixels versus the disabled frame. The default 3.5% drift changed 4,717 samples between phases 0 and 8 seconds with background frozen. Child geometry remained fixed. These are appearance checks, not frame-time benchmarks.

The original and integrated native runs exited cleanly with no diagnostics. Across 1,352 foreground samples, zero samples belonged to the capture runner or engine; the same original foreground process remained active. No OS input was sent and no security warning appeared. This validates source execution with the installed Windows engine; the separately built Windows export was not retrieved or launch-tested.

The screenshots are actual rendered 1280 × 800 images, encoded as WebP at quality 0.94 without fabricated UI or retouching. The two README/guide images deliberately freeze scene and material phases for inspection. Run `demo/light_study/demo.tscn` to assess continuous motion.

The effect suite covers default-off original-shader selection, live Resource changes, replacement-resource detachment, cycle/freeze/resume, independent effect flags, bounded/non-finite inputs, flat/sharp paths, hidden visibility, packed scene reload, and real demo control handlers. No additional screen sample, capture or render target is introduced. Additional shader math and animation updates still require target-device profiling; this Windows check does not broaden version or renderer support.

## Reproduce

After import, run the two regression scripts in README. Open the effect demo and use F6 for rendered inspection. Set a host reduced-motion preference through `motion_enabled`; use the independent background checkbox only for this example scene.
