# Two-Lane Army Runner

Native **iPhone** endless runner (SwiftUI + SceneKit). Portrait only. Not a web wrapper.

You sprint a glowing two-lane corridor, swap lanes to dodge hazards, collect green **+N** soldiers and gold strength orbs, and auto-resolve violet fights by army count.

## Install on iPhone (no Mac required)

GitHub Actions on a hosted Mac (`macos-15-intel`; GitHub retired `macos-14` in Nov 2026, and arm64 `macos-15` was capacity-starved) builds an **unsigned** `.ipa` (a zip of `Payload/TwoLaneArmyRunner.app`). Sideloadly re-signs it with your Apple ID.

1. Open **[Actions](https://github.com/gookberk/two-lane-army-runner/actions/workflows/ios-ipa.yml)**.
2. Wait for **Build unsigned IPA** to finish on `main`, or run it with **Run workflow**.
3. Open the green run → **Artifacts** → download `two-lane-army-runner.ipa`. GitHub wraps artifacts in a zip, so you may get `two-lane-army-runner.ipa.zip`; unzip that to get the `.ipa`.
4. On Windows or Mac, open [Sideloadly](https://sideloadly.io), drop in the `.ipa`, sign in with your Apple ID, and install to a USB-connected iPhone.

Bundle ID is `com.gookberk.TwoLaneArmyRunner`. No Apple certificates or developer account files are stored in this repo.

## Open in Xcode (Mac, optional)

1. Clone the project and open `TwoLaneArmyRunner.xcodeproj`.
2. Pick an iPhone simulator (iPhone 15 / 16). Target is iPhone only, iOS 17+.
3. Signing is off for the CI IPA (`CODE_SIGNING_ALLOWED=NO`). For a local device run, set your Team under **Signing & Capabilities**.
4. Press **Run** (⌘R).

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

## What still needs a Mac (optional)

- Simulator / Xcode debugging
- App Store screenshots from a real device
- Sideloadly on Windows can install the CI `.ipa` without Xcode
