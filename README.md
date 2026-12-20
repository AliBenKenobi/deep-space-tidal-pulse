# Deep Space: Tidal Pulse Rules

A small, asset-free GDScript module extracted from Deep Space. It models timed recovery contracts: accept at the origin, reach a buoy, capture during a recurring window, and return for credits. It provides contract-state transitions, deterministic timing and range/speed predicates, not a complete game.

## Run the tests

Requires Godot 4.8. From this directory:

```sh
godot --headless --path . --script res://tests/test_tidal_pulse.gd
```

The test prints a pass count and exits nonzero on failure. No external dependencies, art, or network access are required. If your Godot binary has a different name, use that name in place of `godot`.

## Integrate the rules

Load `tidal_pulse.gd` using `preload()`. Store the profile returned by each transition. Use `normalize()` to migrate a missing or invalid profile. Use 30 simulation ticks per second, pass a valid buoy index to `window()`, and pass a dictionary for the optional nested `pulse` state when calling `available()`. Treat dictionaries returned by `current()` as read-only definitions.

The caller handles flight, keeps track of continuous alignment for `CAPTURE` ticks, and only calls `capture()` after that time is actually earned. The caller must commit the updated profile and any awarded credits together to prevent paying the same completed contract twice. The module doesn't manage saves, controllers, UI, assets, Android builds, or the rest of the Deep Space game.

## Maintainer

AliBenKenobi (Deep Space).
