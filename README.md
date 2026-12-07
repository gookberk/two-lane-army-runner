# Two-Lane Army Runner

Native **iPhone** endless runner (SwiftUI + SceneKit). Portrait only. Not a web wrapper.

You sprint a glowing two-lane corridor, swap lanes to dodge hazards, collect green **+N** soldiers and gold strength orbs, and auto-resolve violet fights by army count.

## Open and run (Mac required)

This repo was authored on Linux, so it has **not** been built in the iOS Simulator. You need a Mac with **Xcode 15 or later**.

1. Clone or unzip the project.
2. Open `TwoLaneArmyRunner.xcodeproj` in Xcode (double-click, or `open TwoLaneArmyRunner.xcodeproj`).
3. Pick an iPhone simulator (iPhone 15 / 16, any size). The target is iPhone only, iOS 17+.
4. Signing: select your Team under **Signing & Capabilities**. Bundle ID is `com.sakavaaz.TwoLaneArmyRunner`.
5. Press **Run** (⌘R).

First launch shows the title card. Tap **PLAY**, wait through **3-2-1**, then run.

## Controls

- **iPhone:** swipe left/right, or tap the left/right half of the screen
- **Simulator keyboard:** `A` / `D` or arrow keys; space pauses
- One buffered swap (~80 ms) so a slightly early swipe still lands

## Loop

- Start with **5** troops. Green capsules add soldiers. Coral crates and spikes tax the army. Pits end the run.
- Gold orbs apply a short **×1.5** (refresh can reach ×2) to the next fight.
- Violet squads and late gates compare `army × strength` to their badge. Win and keep going (small tax). Lose and the cream **GAME OVER** card shows distance, peak army, and **RETRY**.

## Project layout

```
TwoLaneArmyRunner.xcodeproj/     Xcode project + shared scheme
TwoLaneArmyRunner/
  ArmyRunnerApp.swift            SwiftUI entry
  ContentView.swift              HUD + overlays on the SceneKit view
  Palette.swift                  Navy / teal / coral / violet / gold / cream
  Game/                          Scene, spawn, army, audio, input
  UI/                            Title, countdown, pause, game over
  Sounds/                        Swap, collect, fight, death, pulse
  Assets.xcassets/               App icon + accent
```

No WKWebView. No third-party Swift packages.

## What still needs a Mac

- Build and run in Simulator or on a device
- Pick a signing team
- Optional: App Store screenshots from a real device
