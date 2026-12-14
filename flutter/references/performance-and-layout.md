# Performance, layout & adaptive UI

Sources: [Flutter performance](https://docs.flutter.dev/perf), [layout](https://docs.flutter.dev/ui/layout),
[adaptive & responsive design](https://docs.flutter.dev/ui/adaptive-responsive), and
[accessibility](https://docs.flutter.dev/ui/accessibility-and-internationalization/accessibility).

## Measure first

- Profile on a physical device, in profile mode (`flutter run --profile`), on the slowest device
  you support. Debug mode timings mean nothing.
- Budget: about 16 ms per frame at 60 Hz, about 8 ms at 120 Hz.
- Performance overlay: a red **UI** graph means Dart code (build/layout) is too slow; a red
  **raster** graph means the scene is too expensive to draw. Use DevTools' "Track layouts" to
  find intrinsic passes.

## Rebuild cost

- Keep `build()` cheap and free of side effects; it runs every time an ancestor rebuilds.
- Call `setState` as low in the tree as possible; split big widgets.
- Extract reusable UI into `StatelessWidget` classes, not `Widget _buildHeader()` helper
  methods — a class gives the framework a rebuild boundary and can be `const`.
- `const` constructors and instances let the framework skip unchanged subtrees
  (`prefer_const_constructors`).
- Pass the static part of an animation as `child` to `AnimatedBuilder`/`ListenableBuilder` so
  it builds once.
- Don't override `==` on widgets.

## Expensive rendering

- `saveLayer` (offscreen buffer) is costly. Widgets that can trigger it include `ShaderMask`,
  `ColorFilter`, `Opacity` and `Clip.antiAliasWithSaveLayer`. Apply opacity, clips and shadows to
  small elements, not large groups.
- Fades: `AnimatedOpacity` or `FadeTransition`, not animating an `Opacity` widget. For simple
  shapes, a translucent colour beats `Opacity`.
- Prefer `BoxDecoration(borderRadius: ...)` over clipping; avoid clipping during animations.
- `RepaintBoundary` helps static content that moves or fades, at the cost of GPU memory.

## Lists and intrinsics

- `ListView.builder`, `GridView.builder`, `SliverList` for long lists: they build only visible
  children. `ListView(children: [...])` builds all of them.
- Avoid intrinsic sizing (`IntrinsicHeight`, sizing every cell to the largest): it lays out
  off-screen children. Fix sizes up front.
- Heavy CPU work (parsing a large JSON payload) belongs in `compute`, off the UI thread.

## Layout constraints

> Constraints go down. Sizes go up. Parent sets position.

- A widget gets constraints from its parent, asks children for sizes, positions them, then picks
  its own size within its constraints. It cannot choose its own position or ignore constraints.
- **Tight** constraints allow one size; **loose** allow anything from 0 up to a maximum. `Center`
  and `Align` loosen; `ConstrainedBox` only adds constraints on top of the incoming ones.
- Unbounded constraints cause the classic errors ("BoxConstraints forces an infinite width",
  "Vertical viewport was given unbounded height"): a `ListView` inside a `Column`, or a
  horizontal list inside another horizontal list. Fix by giving the child a bound — `Expanded`,
  `SizedBox`, or `shrinkWrap` for short lists only.
- `Expanded`/`Flexible` split the remaining main-axis space and ignore the child's own size.

## Adaptive & responsive

- Responsive = fit the space; adaptive = usable in the space.
- Decide layouts from the **window size**, not orientation or device type:
  `MediaQuery.sizeOf(context)` (rebuilds only on size changes) or `LayoutBuilder` with
  breakpoints. Don't branch on "phone vs tablet".
- Don't lock orientation.
- Wrap the `Scaffold` body in `SafeArea`; don't read `MediaQueryData.padding` by hand.
- Support touch first, then mouse, trackpad and keyboard for common flows. Keep scroll position
  with `PageStorageKey` across resizes.

## Accessibility

- Tap targets at least 48×48; text and control contrast at least 4.5:1.
- Every control needs a screen-reader label: icon-only buttons get a `tooltip` or `Semantics`
  label. Test with TalkBack and VoiceOver.
- Respect the user's text scaling; don't fix heights on text containers.
- Make important actions undoable; error fields should say how to fix the input.
