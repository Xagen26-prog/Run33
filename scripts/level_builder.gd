class_name LevelBuilder
extends Node2D
## Builds the whole level "The Forgotten Royal Castle" from code:
## geometry, traps, enemies, collectibles, interactives, torches and finale.

const GROUND_Y := 600.0
const LEVEL_END_X := 13000.0
const KILL_Y := 870.0
const FOOT := 30.0

const PINK := Color(1.0, 0.42, 0.72)
const EMERALD := Color(0.3, 0.95, 0.62)
const ROSE := Color(1.0, 0.56, 0.86)

var spawn_pos := Vector2(130.0, GROUND_Y - FOOT)
var total_coins := 0
var royal_stones: Array[Vector2] = []
var portal_pos := Vector2(12450.0, 600.0)

var _coin_root: Node2D
var _decor_root: Node2D
var _block_root: Node2D


# ============================================================ public API

func build(player: Player, camera: Node, hud: Node) -> void:
	_coin_root = Node2D.new()
	_coin_root.name = "Collectibles"
	add_child(_coin_root)
	_decor_root = Node2D.new()
	_decor_root.name = "Decor"
	add_child(_decor_root)
	_block_root = Node2D.new()
	_block_root.name = "Blocks"
	add_child(_block_root)

	add_child(Backdrop.new())
	add_child(Foreground.new())

	_build_geometry()
	_build_low_obstacles()
	_build_fragile_bridge()
	_build_floating_platforms()
	_build_interactives()
	_build_checkpoints()
	_build_hazards()
	_build_enemies()
	_build_collectibles()
	_build_torches()
	_build_finale()

	player.respawned.connect(_on_player_respawned)
	player.setup(self)


func _on_player_respawned() -> void:
	# Restore crumbled slabs, so the fragile bridge is always crossable again.
	var tiles: Array = get_tree().get_nodes_in_group("fragile")
	for t in tiles:
		if t.has_method("reset_tile"):
			t.call("reset_tile")


# ============================================================ helpers

func _solid(x1: float, x2: float, top: float, bottom: float, style: StringName = &"stone") -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var w := x2 - x1
	var h := bottom - top
	body.position = Vector2((x1 + x2) * 0.5, (top + bottom) * 0.5)
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	cs.shape = rect
	body.add_child(cs)
	var vis := PlatformVisual.new()
	vis.setup(Vector2(w, h), style)
	body.add_child(vis)
	_block_root.add_child(body)
	return body


# ============================================================ geometry

func _build_geometry() -> void:
	# --- Section A: start hall
	_solid(-200.0, 1500.0, 600.0, 900.0)
	_solid(-270.0, -200.0, -420.0, 900.0, &"tower")

	# --- Section B: hall after the first glide gap
	_solid(2060.0, 3000.0, 600.0, 900.0)

	# --- Section C: wall-jump shaft base
	_solid(3300.0, 3800.0, 600.0, 900.0)
	# left hanging wall of the shaft (goes up to the ceiling)
	_solid(3540.0, 3600.0, -140.0, 420.0, &"tower")
	# right tower of the shaft
	_solid(3740.0, 3800.0, 140.0, 600.0, &"tower")
	# top platform of the shaft (extends to the right)
	_solid(3740.0, 4460.0, 140.0, 186.0, &"platform")
	# ceiling above the shaft
	_solid(3360.0, 3800.0, -190.0, -140.0)

	# --- Section D: hall with pad, secret balcony, flip plates and gate
	_solid(4640.0, 6400.0, 600.0, 900.0)
	# upper platform reached with the rune pad
	_solid(5030.0, 5600.0, 300.0, 344.0, &"platform")
	# hidden secret ledge under the launch arc
	_solid(4340.0, 4620.0, 500.0, 538.0, &"platform")

	# --- Section E: hall with pad #2, pendulum and knight
	_solid(6960.0, 9000.0, 600.0, 900.0)
	# upper platform reached with the second rune pad
	_solid(7400.0, 7960.0, 300.0, 344.0, &"platform")

	# --- Section F: floor before the final glide gap
	_solid(10300.0, 11100.0, 600.0, 900.0)

	# --- Section G: finishing floor with the portal
	_solid(11800.0, 13100.0, 600.0, 900.0)


func _build_low_obstacles() -> void:
	# barrels, low steps and small slimes: the princess vaults them automatically
	var barrel := LowObstacle.new()
	barrel.setup(&"barrel", 780.0, GROUND_Y, Vector2(46.0, 48.0))
	_decor_root.add_child(barrel)

	var step := LowObstacle.new()
	step.setup(&"step", 1105.0, GROUND_Y, Vector2(72.0, 24.0))
	_decor_root.add_child(step)

	var slime := LowObstacle.new()
	slime.setup(&"slime", 1370.0, GROUND_Y, Vector2(46.0, 30.0))
	_decor_root.add_child(slime)


func _build_fragile_bridge() -> void:
	# 5 crumbling slabs between sections B and C (x = 3000..3300)
	for i in 5:
		var tile := FragileTile.new()
		tile.setup(Vector2(3030.0 + float(i) * 60.0, 611.0), Vector2(60.0, 22.0))
		add_child(tile)


func _build_floating_platforms() -> void:
	# Section E -> F: three moving platforms over the spike pit (x = 9000..10300)
	var p1 := MovingPlatform.new()
	p1.setup(Vector2(9260.0, 503.0), Vector2(200.0, 26.0), 50.0, 1.3, 0.0)
	add_child(p1)
	var p2 := MovingPlatform.new()
	p2.setup(Vector2(9660.0, 443.0), Vector2(200.0, 26.0), 55.0, 1.6, 1.7)
	add_child(p2)
	var p3 := MovingPlatform.new()
	p3.setup(Vector2(10000.0, 483.0), Vector2(200.0, 26.0), 50.0, 1.9, 3.1)
	add_child(p3)


# ============================================================ interactives

func _build_interactives() -> void:
	# D: flip plate on the upper platform -> turns the run back to the left
	var flip1 := PressurePlate.new()
	flip1.setup(&"flip", true)
	flip1.position = Vector2(5350.0, 300.0)
	add_child(flip1)

	# D: flip plate on the hidden ledge -> turns the run right again
	var flip2 := PressurePlate.new()
	flip2.setup(&"flip", true)
	flip2.position = Vector2(4460.0, 500.0)
	add_child(flip2)

	# D: portcullis and its tall pressure plate
	var gate := Gate.new()
	gate.setup(Vector2(6150.0, 450.0), Vector2(40.0, 300.0))
	add_child(gate)
	var gate_plate := PressurePlate.new()
	gate_plate.setup(&"gate", false, gate, true)
	gate_plate.position = Vector2(5880.0, GROUND_Y)
	add_child(gate_plate)

	# rune launch pads
	var pad1 := RunePad.new()
	pad1.position = Vector2(4780.0, GROUND_Y)
	pad1.strength = -1150.0
	add_child(pad1)

	var pad2 := RunePad.new()
	pad2.position = Vector2(7240.0, GROUND_Y)
	pad2.strength = -1150.0
	add_child(pad2)


func _build_checkpoints() -> void:
	var spots: Array[Vector2] = [
		Vector2(250.0, 600.0),
		Vector2(2140.0, 600.0),
		Vector2(3370.0, 600.0),
		Vector2(4030.0, 140.0),
		Vector2(4720.0, 600.0),
		Vector2(6310.0, 600.0),
		Vector2(7080.0, 600.0),
		Vector2(8080.0, 600.0),
		Vector2(10370.0, 600.0),
		Vector2(11880.0, 600.0),
	]
	for s in spots:
		var cp := Checkpoint.new()
		cp.position = s
		add_child(cp)


# ============================================================ hazards

func _build_hazards() -> void:
	# spike strips in the pits (visible below the floor edge)
	_spikes(1520.0, 2040.0, 692.0)
	_spikes(3015.0, 3290.0, 700.0)
	_spikes(6420.0, 6940.0, 692.0)
	_spikes(9040.0, 10260.0, 692.0)
	_spikes(11120.0, 11780.0, 692.0)

	# swinging pendulum blades
	_pendulum(2450.0, 330.0, 220.0, 0.9, 2.2, 0.0)
	_pendulum(2800.0, 330.0, 220.0, 0.9, 2.0, 0.7)
	_pendulum(7640.0, 330.0, 220.0, 0.95, 2.2, 0.4)


func _spikes(x1: float, x2: float, y: float) -> void:
	var h := Hazard.new()
	h.setup_spikes(x2 - x1)
	h.position = Vector2(x1, y)
	add_child(h)


func _pendulum(x: float, pivot_y: float, arm: float, max_ang: float, speed: float, phase: float) -> void:
	var h := Hazard.new()
	h.setup_pendulum(arm, max_ang, speed, phase)
	h.position = Vector2(x, pivot_y)
	add_child(h)


# ============================================================ enemies

func _build_enemies() -> void:
	# dark knights patrolling the halls (stomp from above to defeat)
	_knight(5200.0, 5480.0, 70.0, 5340.0)     # under the upper platform, section D
	_knight(8260.0, 8800.0, 85.0, 8400.0)     # section E after the pendulum
	_knight(10520.0, 10980.0, 90.0, 10700.0)  # section F before the final glide


func _knight(x_min: float, x_max: float, spd: float, start_x: float) -> void:
	var k := DarkKnight.new()
	k.position = Vector2(start_x, GROUND_Y)
	k.setup(x_min, x_max, spd, start_x)
	add_child(k)


# ============================================================ collectibles

func _build_collectibles() -> void:
	# --- Section A: tutorial arcs
	_coin_line(300.0, 450.0, 545.0, 4)
	_coin_arc(780.0, 590.0, 125.0, 208.0, 332.0, 6)
	_coin_arc(1105.0, 590.0, 100.0, 210.0, 330.0, 5)
	_coin_arc(1370.0, 590.0, 100.0, 210.0, 330.0, 5)

	# --- First glide gap (1500..2060)
	_coin_trail([
		Vector2(1560.0, 520.0), Vector2(1625.0, 470.0), Vector2(1695.0, 428.0),
		Vector2(1775.0, 405.0), Vector2(1865.0, 410.0), Vector2(1955.0, 428.0),
		Vector2(2040.0, 458.0), Vector2(2105.0, 505.0), Vector2(2160.0, 545.0),
	])

	# --- Section B
	_coin_line(2160.0, 2250.0, 535.0, 3)
	_coin_line(3060.0, 3240.0, 535.0, 4)

	# --- Wall-jump shaft and top platform
	_coin(3655.0, 480.0)
	_coin(3685.0, 350.0)
	_coin(3655.0, 220.0)
	_coin(3685.0, 95.0)
	_coin_line(3900.0, 4180.0, 94.0, 4)
	_stone(4300.0, 95.0, EMERALD)   # Royal Stone #1

	# --- Drop from the shaft platform
	_coin_trail([
		Vector2(4520.0, 370.0), Vector2(4600.0, 450.0), Vector2(4680.0, 520.0),
	])

	# --- Section D: upper platform, secret ledge, ground
	_coin_line(5140.0, 5260.0, 246.0, 3)
	_coin(5750.0, 540.0)
	_coin(6260.0, 540.0)
	_coin(6310.0, 535.0)
	_coin(4410.0, 452.0)
	_chest(4550.0, 500.0, PINK)     # Royal Stone #2 in the secret chest

	# --- Second glide gap (6400..6960)
	_coin_trail([
		Vector2(6460.0, 520.0), Vector2(6530.0, 470.0), Vector2(6600.0, 428.0),
		Vector2(6690.0, 405.0), Vector2(6780.0, 410.0), Vector2(6870.0, 428.0),
		Vector2(6950.0, 458.0), Vector2(7040.0, 525.0),
	])

	# --- Section E
	_coin_line(7010.0, 7130.0, 540.0, 3)
	_coin_line(7600.0, 7780.0, 246.0, 4)
	_stone(7880.0, 250.0, ROSE)     # Royal Stone #3 on the upper route
	_coin(8880.0, 540.0)
	_coin(8930.0, 540.0)

	# --- Floating platforms gap (9000..10300)
	_coin_trail([
		Vector2(9200.0, 400.0), Vector2(9260.0, 382.0), Vector2(9320.0, 400.0),
		Vector2(9460.0, 445.0),
		Vector2(9600.0, 335.0), Vector2(9660.0, 318.0), Vector2(9720.0, 335.0),
		Vector2(9940.0, 380.0), Vector2(10000.0, 362.0), Vector2(10060.0, 380.0),
	])

	# --- Section F
	_coin_line(10450.0, 10590.0, 540.0, 4)
	_coin_arc(10750.0, 590.0, 120.0, 205.0, 335.0, 5)

	# --- Final glide gap (11100..11800)
	_coin_trail([
		Vector2(11170.0, 500.0), Vector2(11250.0, 450.0), Vector2(11340.0, 425.0),
		Vector2(11440.0, 415.0), Vector2(11540.0, 425.0), Vector2(11630.0, 450.0),
		Vector2(11710.0, 490.0), Vector2(11770.0, 535.0),
	])

	# --- Final floor
	_coin_line(11950.0, 12270.0, 540.0, 6)


func _coin(x: float, y: float) -> void:
	var c := Collectible.new()
	c.setup(&"coin")
	c.position = Vector2(x, y)
	_coin_root.add_child(c)
	total_coins += 1


func _coin_line(x1: float, x2: float, y: float, count: int) -> void:
	if count <= 1:
		_coin(x1, y)
		return
	for i in count:
		var f := float(i) / float(count - 1)
		_coin(lerpf(x1, x2, f), y)


func _coin_arc(cx: float, cy: float, radius: float, a0_deg: float, a1_deg: float, count: int) -> void:
	for i in count:
		var f := float(i) / float(maxi(1, count - 1))
		var a := deg_to_rad(lerpf(a0_deg, a1_deg, f))
		_coin(cx + cos(a) * radius, cy + sin(a) * radius)


func _coin_trail(points: Array) -> void:
	for p in points:
		var v: Vector2 = p
		_coin(v.x, v.y)


func _stone(x: float, y: float, tint: Color) -> void:
	var s := Collectible.new()
	s.setup(&"stone", tint)
	s.position = Vector2(x, y)
	_coin_root.add_child(s)
	royal_stones.append(Vector2(x, y))


func _chest(x: float, floor_y: float, tint: Color) -> void:
	var c := Collectible.new()
	c.setup(&"chest", tint)
	c.position = Vector2(x, floor_y - 25.0)
	_coin_root.add_child(c)
	royal_stones.append(Vector2(x, floor_y - 50.0))


# ============================================================ decor

func _build_torches() -> void:
	var spots: Array[Vector2] = [
		Vector2(250.0, 390.0), Vector2(600.0, 350.0), Vector2(960.0, 390.0), Vector2(1280.0, 350.0),
		Vector2(2200.0, 380.0), Vector2(2650.0, 350.0), Vector2(2950.0, 380.0),
		Vector2(4380.0, 104.0),
		Vector2(4740.0, 390.0), Vector2(5500.0, 360.0), Vector2(5790.0, 380.0), Vector2(6260.0, 370.0),
		Vector2(7020.0, 380.0), Vector2(7160.0, 350.0), Vector2(8060.0, 380.0), Vector2(8140.0, 350.0),
		Vector2(8880.0, 380.0),
		Vector2(10420.0, 380.0), Vector2(10950.0, 360.0),
		Vector2(11980.0, 380.0), Vector2(12250.0, 360.0), Vector2(12740.0, 380.0),
	]
	for s in spots:
		var t := Torch.new()
		t.position = s
		_decor_root.add_child(t)


func _build_finale() -> void:
	var portal := Portal.new()
	portal.position = portal_pos
	add_child(portal)
