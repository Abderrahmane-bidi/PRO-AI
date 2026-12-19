# PRO FIRE — Android 3D Training Prototype

This is an original, offline 3D movement/training prototype made with Godot 4.3. It contains no weapons or combat mechanics.

## Included
- 3D arena with simple cover obstacles.
- Third-person player camera and movement.
- Jumping.
- On-screen touch buttons and keyboard controls.

## Android build
A GitHub Actions workflow in `.github/workflows/pro-fire-android.yml` exports a debug APK when this project changes or when manually started from Actions.

The APK is uploaded as the workflow artifact named `PRO-FIRE-Android-APK`.

## Not included
Online multiplayer, matchmaking, combat, weapons, bots, or production release signing are not implemented.
