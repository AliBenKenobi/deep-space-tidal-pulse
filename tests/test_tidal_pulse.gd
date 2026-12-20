extends SceneTree

const Pulse = preload("res://tidal_pulse.gd")
var checked := 0
var failed := 0

func _initialize() -> void:
	var fresh := Pulse.normalize(null)
	check(fresh == {"phase": Pulse.IDLE, "buoy": 0}, "old save defaults")
	check(Pulse.normalize({"phase": "RETURN", "buoy": -1}) == fresh, "invalid save fields")
	check(Pulse.normalize({"phase": Pulse.RETURN, "buoy": 3}) == {"phase": Pulse.RETURN, "buoy": 0}, "out-of-range buoy")
	check(Pulse.accept(fresh, -1) == fresh, "wrong origin cannot start")
	var outbound := Pulse.accept(fresh, Pulse.ORIGIN)
	check(outbound.phase == Pulse.OUTBOUND and fresh.phase == Pulse.IDLE, "accept without mutating input")
	check(Pulse.release(outbound, -1) == outbound, "wrong origin cannot release")
	check(Pulse.release(outbound, Pulse.ORIGIN) == fresh, "release at origin")
	check(Pulse.capture(fresh) == fresh, "idle cannot capture")
	check(Pulse.finish(outbound, Pulse.ORIGIN).credits == 0, "cannot reward uncaptured contract")
	var returning := Pulse.capture(outbound)
	check(returning.phase == Pulse.RETURN and outbound.phase == Pulse.OUTBOUND, "capture advances only returned profile")
	check(Pulse.capture(returning) == returning, "second capture does not advance")
	check(Pulse.finish(returning, -1) == {"ok": false, "credits": 0, "profile": returning}, "wrong origin cannot reward")
	var finished := Pulse.finish(returning, Pulse.ORIGIN)
	check(finished.ok and finished.credits == 285 and finished.profile == {"phase": Pulse.IDLE, "buoy": 1}, "reward and select next buoy")
	check(Pulse.finish(finished.profile, Pulse.ORIGIN).credits == 0, "replay on updated profile does not pay")
	var wrapped := Pulse.finish({"phase": Pulse.RETURN, "buoy": 2}, Pulse.ORIGIN)
	check(wrapped.ok and wrapped.credits == 330 and wrapped.profile == fresh, "wrap the buoy list")
	check(Pulse.available({"level": -1, "system": Pulse.SYSTEM, "result": 0, "pulse": outbound}), "active local contract is available")
	check(not Pulse.available({"level": -1, "system": -1, "result": 0, "pulse": outbound}), "wrong system")
	check(not Pulse.available({"level": -1, "system": Pulse.SYSTEM, "result": 0}), "missing contract is idle")
	check(Pulse.aligned(Vector3(150, 0, 0), Vector3(22, 0, 0), Vector3.ZERO), "exact range and speed boundaries")
	check(not Pulse.aligned(Vector3(151, 0, 0), Vector3.ZERO, Vector3.ZERO), "range exceeded")
	check(not Pulse.aligned(Vector3.ZERO, Vector3(23, 0, 0), Vector3.ZERO), "speed exceeded")
	check(Pulse.window(Pulse.FIRST_OPEN - 1, 0) == {"open": false, "remaining": 1}, "tick before first opening")
	check(Pulse.window(Pulse.FIRST_OPEN, 0) == {"open": true, "remaining": Pulse.OPEN_FOR}, "first opening")
	var last_start := Pulse.FIRST_OPEN + Pulse.OPEN_FOR - Pulse.CAPTURE
	check(Pulse.can_start(Pulse.window(last_start, 0)), "exactly enough time can start")
	check(not Pulse.can_start(Pulse.window(last_start + 1, 0)), "one tick too late cannot start")
	check(Pulse.window(Pulse.FIRST_OPEN + Pulse.OPEN_FOR, 0) == {"open": false, "remaining": Pulse.PERIOD - Pulse.OPEN_FOR}, "window closes at boundary")
	check(Pulse.window(Pulse.FIRST_OPEN + Pulse.PERIOD, 0).open, "subsequent cycle reopens")
	check(Pulse.window(Pulse.FIRST_OPEN, 1) == {"open": false, "remaining": 51}, "second buoy time offset")
	print("Tidal Pulse rules: %d/%d checks passed." % [checked - failed, checked])
	quit(0 if failed == 0 else 1)

func check(condition: bool, label: String) -> void:
	checked += 1
	if not condition:
		failed += 1
		push_error(label)
