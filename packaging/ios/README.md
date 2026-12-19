# Starling iOS prototype

An experimental, unofficial port of [Starling v0.9.3](https://github.com/starling-client/starling/tree/v0.9.3), based on [Sunrise](https://github.com/sunrise-org/sunrise). The first milestone is to render an offline single-player world using Metal. Full touchscreen gameplay, Microsoft sign-in, and on-device resource preparation are outside this milestone.

## Build

Use a Mac with Xcode, the appropriate iOS SDK, and Rust stable (1.95 or newer). Run the commands at the root of the patched Starling v0.9.3 source tree:

```sh
rustup target add aarch64-apple-ios aarch64-apple-ios-sim
bash packaging/ios/build.sh device
bash packaging/ios/build.sh simulator
```

- `target/ios/iphoneos/Starling-unsigned.ipa` requires iOS app signing and a provisioning profile for the target device before it can be installed on an iPhone or iPad.
- `target/ios/iphonesimulator/Starling.app` is for an Apple Silicon iOS simulator. Boot a simulator and run `xcrun simctl install booted target/ios/iphonesimulator/Starling.app`.
- The **iOS prototype** workflow builds both targets on pushes to `ios-prototype` and uploads the outputs.

## Supply game resources

Prepare resources from your own copy of Minecraft: Java Edition using Starling's `sunrise-prepare` on a computer with JDK 25. From the same source tree:

```sh
cargo run --release -p sunrise-prepare -- --prepare --complete \
  --minecraft-dir /path/to/.minecraft --server-jar /path/to/server.jar \
  --output /path/to/resources
```

On iPhone or iPad, launch the app once, close it, then copy the resulting `resources` directory into the app's **On My iPhone** or **On My iPad** folder in Files. For a simulator, put it in `Documents/resources` inside the data container shown by `xcrun simctl get_app_container booted org.starlingprototype.ios data`. The file `sunrise-resources.json` must be directly inside `resources`. Restart the app to open the `iOS Prototype` world. Saves are in `Documents/game/saves`.

The package does not contain Minecraft's resources. If you publish a build, follow Starling's licence and make that build's source available alongside it.
