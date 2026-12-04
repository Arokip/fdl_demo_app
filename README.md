# Flutter diagram gallery

Twelve runnable examples use the public diagram_editor API. Each board supports touch and mouse input and links back to its source. [Open the gallery](https://arokip.github.io/fdl_demo_app/).

[![Morning edition production board](doc/images/workflow-desktop.png)](https://arokip.github.io/fdl_demo_app/#/workflow)

| Prepared board | What to try | Source |
| --- | --- | --- |
| [Morning edition](https://arokip.github.io/fdl_demo_app/#/workflow) | Edit the headline of a task, mark it ready and drag a colored output port to an input. Tap a wire and choose **Connector style** (or **Wires** on a phone). Switch between direct lines, rounded elbows and smooth curves, change the marker and drag the line itself to add a bend. Undo restores the previous graph. | [Workflow](lib/gallery/workflow.dart), [task widgets](lib/gallery/task.dart), [connector inspector](lib/gallery/wire_settings.dart) |
| [Audio patch bay](https://arokip.github.io/fdl_demo_app/#/patch-bay) | Route seven modules, select a signal processor and adjust its gain or mute it. Tap a cable to unpatch it, then drag between its jacks to reconnect. The meters downstream of the module recompute from the current cable graph. The simulation displays levels and runs without audio hardware. | [Patch bay](lib/gallery/patch_bay.dart) |
| [Warehouse lineage](https://arokip.github.io/fdl_demo_app/#/lineage) | Compare the finance and returns reports. Tap a dataset to trace all of its upstream dependencies, then rearrange the nodes and edit a connection. Each table carries its schema or downstream use. | [Lineage](lib/gallery/lineage.dart) |
| [Dispatch states](https://arokip.github.io/fdl_demo_app/#/state-machine) | Advance a shipment through queued, packed, booked and delivered. Try the cancellation or address-hold branch, follow its recorded path and reset the shipment to explore another branch. | [State machine](lib/gallery/dispatch.dart) |

<img src="doc/images/workflow-mobile.png" alt="Editable newsroom diagram in a portrait mobile browser" width="200"> <img src="doc/images/patch-bay-mobile.png" alt="Signal cables, module levels and a gain control" width="200"> <img src="doc/images/lineage-mobile.png" alt="Traced upstream warehouse dependencies" width="200"> <img src="doc/images/dispatch-mobile.png" alt="Interactive state machine for dispatching a parcel" width="200">

## Focused examples

| Example | What to try |
| --- | --- |
| [Document exchange](lib/gallery/document_exchange.dart) | Save a diagram on the device, copy its JSON, replace the graph from a legacy sample and export the migrated document. |
| [Frame benchmark](lib/gallery/benchmark.dart) | Measure a repeatable five-second pan, zoom or node drag with viewport culling on or off. |
| [Shape editor](lib/simple_diagram_editor/widget/editor.dart) | Drag custom shapes onto the canvas and style or connect them. |
| [Starter diagram](lib/pub_example/pub_editor.dart) | Tap to create nodes, connect them and move them around. |
| [Ports](lib/ports_example/ports_editor.dart) | Connect colored child components as ports. |
| [Hierarchy](lib/hierarchical_example/hierarchical_editor.dart) | Assign a parent and move its descendants. |
| [Widget components](lib/complex_example/complex_editor.dart) | Interact with custom Flutter widgets on the canvas. |
| [Grid snapping](lib/grid_example/grid_editor.dart) | Drag rectangles against a visible grid and change snapping. |

## Try it on a phone

Open the hosted gallery in a mobile browser. Android users can also download the installable example app from the [2.0.0 gallery release](https://github.com/Arokip/fdl_demo_app/releases/tag/v2.0.0%2B3). The APK uses a development signing key for device testing. To test on an iPhone, use Safari or run the iOS app from source with development signing.

## Run locally

CI uses Flutter 3.41.9. The gallery depends on the library through a sibling checkout so you can test changes to both repositories together.

```sh
git clone https://github.com/Arokip/flutter_diagram_editor.git
git clone https://github.com/Arokip/fdl_demo_app.git
cd fdl_demo_app
./tool/run-gallery.sh -d chrome
```

Choose the same release branch in both repositories when testing a release candidate. Run `flutter devices` for available targets. For a USB-connected Android or iOS phone, enable developer mode and run the following command using its device ID. Flutter requires development signing to run on a physical iPhone.

```sh
./tool/run-gallery.sh --profile -d DEVICE_ID
```

To test through a phone browser on the same network, run `./tool/run-gallery.sh -d web-server --web-hostname 0.0.0.0 --web-port 8080` and open the host computer's LAN address on port 8080.

## Frame benchmark

The graph contains 25 rows of 40 components. The 39 links within each row give 975 links. **Run 5 s** resets the camera and first node, then performs the selected motion on each Flutter ticker callback. Pan and zoom use the same scale gesture handlers as the interactive canvas. The result gives the sample count, median, 95th percentile and maximum elapsed time between consecutive callbacks in milliseconds. Culling removes offscreen widgets from the rendered scene and keeps the full graph in the model.

Run each workload more than once in profile mode on a physical device. Record the platform, device, build mode, refresh rate, viewport and culling setting alongside the numbers. The 60 Hz frame interval is about 16.7 ms. Reported intervals include any scheduling delays. For separate build and raster timings, record the same run in DevTools Performance.

## Verify and build

```sh
flutter pub get
flutter analyze
flutter test
flutter test integration_test/gallery_device_test.dart -d DEVICE_ID
flutter test integration_test/gallery_showcases_test.dart -d DEVICE_ID
flutter build web --release --no-web-resources-cdn --base-href /fdl_demo_app/
flutter build apk --release
```

The device tests save and reopen a migrated document, edit a workflow, run the benchmark and exercise all four prepared boards. To capture the boards as they render on an iPhone simulator, run the showcase driver:

```sh
flutter drive --target integration_test/gallery_showcases_test.dart \
  --driver test_driver/gallery_screenshots.dart \
  --dart-define=CAPTURE_GALLERY=true -d DEVICE_ID
```

The driver writes gallery, workflow, audio, lineage and state-machine PNGs under `build/showcase-screenshots/`. Override the output directory with `GALLERY_SCREENSHOTS`. The bundled Spectral typeface is distributed under the [SIL Open Font License](assets/fonts/Spectral-OFL.txt).

For installation testing, the Android release build uses the local debug key and produces `build/app/outputs/flutter-apk/app-release.apk`. Device saves are local to the app or browser origin.

GitHub Actions checks out the matching library branch when available and falls back to its master branch. A manual workflow run can pin a library tag or commit using `library_ref`. The workflow analyzes, tests and builds each change. Master builds deploy the generated site to GitHub Pages using the Actions publishing source.
