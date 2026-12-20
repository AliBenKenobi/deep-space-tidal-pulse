extends RefCounted
## Pelagos contracts are separate from cargo, rescue, the campaign and
## the Silent Lattice. Data-only profile survives landing, jumps and old saves.
const SYSTEM := 3
const ORIGIN := 9
const IDLE := 0
const OUTBOUND := 1
const RETURN := 2
const RANGE := 150.
const APPROACH := 87.
const MAX_SPEED := 22.
const HZ := 30
const PERIOD := 13 * HZ
const OPEN_FOR := 135 # 4.5 simulated seconds
const CAPTURE := 72 # 2.4 seconds of continuous alignment
const FIRST_OPEN := 5 * HZ
const BUOYS := [
	{"label":"Windward buoy","pos":Vector3(-4320,-920,4220),"pay":285,"phase":0,"band":"LANTERN CURRENT"},
	{"label":"Glasswater buoy","pos":Vector3(-4700,-420,4050),"pay":310,"phase":51,"band":"GLASSWATER SHELF"},
	{"label":"Breathline buoy","pos":Vector3(-3930,-1430,4850),"pay":330,"phase":102,"band":"BREATHLINE TIDE"}
]

static func normalize(value: Variant) -> Dictionary:
	var source: Dictionary=value if value is Dictionary else {}
	var phase: Variant=source.get("phase",IDLE)
	var buoy: Variant=source.get("buoy",0)
	if not buoy is int or buoy<0 or buoy>=BUOYS.size():buoy=0
	if not phase is int or phase not in [IDLE,OUTBOUND,RETURN]:phase=IDLE
	return {"phase":phase,"buoy":buoy}

static func current(profile: Dictionary) -> Dictionary:
	return BUOYS[normalize(profile).buoy]

static func accept(profile: Variant, site: int) -> Dictionary:
	var p:=normalize(profile)
	if site==ORIGIN and p.phase==IDLE:p.phase=OUTBOUND
	return p

static func release(profile: Variant, site: int) -> Dictionary:
	var p:=normalize(profile)
	if site==ORIGIN and p.phase==OUTBOUND:p.phase=IDLE
	return p

static func capture(profile: Variant) -> Dictionary:
	var p:=normalize(profile)
	if p.phase==OUTBOUND:p.phase=RETURN
	return p

static func finish(profile: Variant, site: int) -> Dictionary:
	var p:=normalize(profile)
	if site!=ORIGIN or p.phase!=RETURN:return {"ok":false,"credits":0,"profile":p}
	var reward: int=BUOYS[p.buoy].pay
	p.buoy=(p.buoy+1)%BUOYS.size()
	p.phase=IDLE
	return {"ok":true,"credits":reward,"profile":p}

static func available(state: Dictionary) -> bool:
	return state.get("level",0)==-1 and state.get("system",-1)==SYSTEM \
		and state.get("result",-1)==0 and state.get("pulse",{}).get("phase",IDLE)!=IDLE

static func aligned(pos: Vector3, vel: Vector3, buoy: Vector3) -> bool:
	return pos.distance_squared_to(buoy)<=RANGE*RANGE and vel.length_squared()<=MAX_SPEED*MAX_SPEED

static func window(step: int, buoy: int) -> Dictionary:
	# Pulse time belongs to fixed simulation ticks, never date, wall time, or FPS.
	# Countdown at tick 0 includes the launch delay.
	var first:=FIRST_OPEN+int(BUOYS[buoy].phase)
	if step<first:return {"open":false,"remaining":first-step}
	var t:=posmod(step-first,PERIOD)
	if t<OPEN_FOR:return {"open":true,"remaining":OPEN_FOR-t}
	return {"open":false,"remaining":PERIOD-t}

static func can_start(phase: Dictionary) -> bool:
	return phase.open and phase.remaining>=CAPTURE
