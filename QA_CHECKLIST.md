# Pipe Bloom — Manual QA Checklist

Use this checklist on an Android emulator or physical Android device before release.

## 1. Cold Launch & Persistence
- [ ] Cold-start the app: verify portrait orientation lock immediately with no landscape flash.
- [ ] Verify Main Menu renders the "Pipe Bloom" petal logo, `0 / 90 Blooms`, and `Play · Level 1`.
- [ ] Complete Level 1, force-close the app from Android Recents, and relaunch.
- [ ] Confirm Main Menu now shows `Play · Level 2` and earned blooms persist.
- [ ] Open Level Select: confirm Level 1 displays 1–3 pink flower icons, Level 2 glows in aqua as the current level, and Levels 3–30 show padlocks.
- [ ] Change Settings (Sound, Music, Vibration, Language to Bahasa Indonesia), force-close, relaunch, and verify all preferences persist from the first frame.

## 2. Core Gameplay & Mechanics
- [ ] Tap rotatable pipes (`straight`, `elbow`, `tee`, `cross`): verify smooth 90° clockwise rotation (`easeOutBack`), even when wrapping from 270° back to 0° (no backwards spin).
- [ ] Tap a locked pipe (Level 5+): verify small upright padlock icon, horizontal shake animation, medium haptic bump, and move counter unchanged.
- [ ] Tap empty soil tiles: verify no move added, no sound, and no animation.
- [ ] Connect a path of 3+ tiles to water: verify tile-by-tile staggered aqua flow wave, white non-color flow beads, and aqua droplet burst particles at the newly connected joint.
- [ ] Reach a flower bud: verify petal-unfurl scale bloom animation and bloom chime.
- [ ] Reach all flowers on a multi-flower level (e.g., Level 4 or Level 15): verify petal shower celebration followed by `"Level Complete!"` dialog with staggered star animation.
- [ ] Verify star rating thresholds: `≤ par` = 3 stars, `≤ par × 1.5` = 2 stars, `> par × 1.5` = 1 star.
- [ ] Test **Undo** across 5+ consecutive moves: verify counter-clockwise rotation animation, exact move restoration, and water draining cleanly.
- [ ] Test **Hint**: verify one misaligned solution tile highlights with an aqua glow ring, and rotating it clears the highlight.
- [ ] Test **Restart**: verify board returns to scrambled start state and moves reset to `0`.

## 3. Tutorial Overlay (Levels 1–3)
- [ ] Enter Level 1 for the first time: verify `Tip 1 / 3` card appears without hiding the puzzle pipes.
- [ ] Tap **Got it** (or tap a pipe directly): verify tip dismisses and does not reappear when replaying Level 1.
- [ ] Enter Level 2: verify `Tip 2 / 3` appears; tap **Skip** and verify neither Level 2 nor Level 3 shows tutorials afterward (including after app restart).

## 4. Navigation, Pause & Edge Cases
- [ ] Verify smooth fade + slight-scale transitions between Menu, Level Select, Gameplay, and Settings.
- [ ] Switch between all 3 world tabs (**Spring Meadow**, **Lotus Pond**, **Sakura Hill**) on Level Select and verify levels 1–10, 11–20, and 21–30 load cleanly.
- [ ] Tap a locked level tile: confirm it does not launch gameplay.
- [ ] During gameplay, press the Android hardware/gesture **Back** button AND the top-left **Pause** icon: verify `PauseDialog` opens (never exits immediately and never stacks duplicate dialogs on rapid presses).
- [ ] Verify `Resume`, `Restart`, `Level Select`, `Menu`, and inline Sound/Music/Vibration toggles in `PauseDialog`.
- [ ] Rapid-tap a single pipe 10+ times quickly: verify zero frame freeze, accurate move count, and clean animation catch-up.
- [ ] Rapid-tap tiles right as the winning move completes: verify post-win taps are ignored and the win dialog opens only once.

## 5. Audio, Haptics & Lifecycle
- [ ] Confirm calm looping garden background music starts on launch when Music is enabled.
- [ ] Toggle **Music** OFF in Settings or Pause dialog: confirm music pauses immediately; toggle ON to confirm immediate resume.
- [ ] Toggle **Sound Effects** OFF: confirm rotate, water connect, bloom, win, and button tap SFX silence immediately.
- [ ] Toggle **Vibration** OFF: confirm tile taps, locked shakes, buttons, and wins emit zero haptic feedback.
- [ ] Press Android **Home** (or switch apps) while music is playing: confirm music pauses immediately in the background and resumes when returning to Pipe Bloom.
- [ ] Repeat background/foreground cycle with Music toggled OFF: confirm music remains silent on return.

## 6. Accessibility, Localization & Responsive Screens
- [ ] Switch language between **English** and **Bahasa Indonesia** in Settings: verify every screen (Menu, Level Select, World Tabs, Gameplay HUD, Tutorial, Pause Dialog, Win Dialog, Settings) updates immediately without missing strings or overflow.
- [ ] Enable Android **Grayscale / Color Correction** (Developer Options → Simulate color space): verify water-filled pipes remain clearly distinguishable from dry pipes via high-contrast centerline water flow beads and lit tile borders.
- [ ] Enable Android **TalkBack**: verify tiles announce type, grid position, water/bloom state, and lock status; verify HUD move/star pill and buttons announce cleanly without duplicate labels.
- [ ] Set Android Font Size to **Largest (1.5x–1.6x+)** and test on a small device (`360×640`) and large tablet (`1024×1366`): verify zero yellow/black overflow bars and strictly square tiles on 4×4 through 7×7 boards.
- [ ] Open Flutter DevTools Performance overlay (profile mode) on a 7×7 Sakura Hill level: confirm smooth 60fps UI/raster frame times during pipe rotations, droplet splashes, and petal celebrations.
