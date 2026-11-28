# Blockerino Flutter

This directory is the Flutter implementation of the Blockerino game. The
original Expo app remains at the repository root while this port is developed.

## Run

Install Flutter, then from this directory run:

```bash
flutter pub get
flutter run
```

Run the game-rule tests with:

```bash
flutter test
```

The Flutter port currently includes:

- Classic (8x8) and Chaos (10x10) modes
- Weighted random piece generation
- Board collision and line clearing
- Tap or drag-and-drop piece placement
- Score and combo tracking
- Local high-score persistence
- Pixel-style fonts and responsive board sizing

The source is organized so the game rules in `lib/models` and `lib/game_state.dart`
can be tested independently of the widgets.
