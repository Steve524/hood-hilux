extends RefCounted
## Dimensions in metres. The truck faces +Z, with the tyre contact plane at Y=0.
## Keep the moving tailgate and wheels separate from the body.

const SIZE := 1.12
const HINGE := Vector3(0, 0.82, -2.603)

const WHITE := Color("f7f7f2")
const SHADE := Color("dedfdb")
const BLACK := Color("15181c")
const TRIM := Color("282b30")
const GLASS := Color("23323e")
const STEEL := Color("a3a7aa")
const LAMP := Color("ebfcff")
const RED := Color("ce2126")
const RUBBER := Color("191a1b")

const PALETTE := [WHITE, SHADE, BLACK, TRIM, GLASS, STEEL, LAMP, RED, RUBBER,
	Color("85888b"), Color("515459"), Color("41454a")]

var surface := SurfaceTool.new()


func build() -> Node3D:
	var root := Node3D.new()
	root.name = "HiluxBody"
	var paint := StandardMaterial3D.new()
	# The dent shader samples albedo but ignores vertex colors.
	var strip := Image.create(PALETTE.size(), 1, false, Image.FORMAT_RGB8)
	for i in PALETTE.size():
		strip.set_pixel(i, 0, PALETTE[i])
	paint.albedo_texture = ImageTexture.create_from_image(strip)
	paint.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = 0.58
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(paint)
	_shell()
	_cab()
	_front()
	_tail()
	for s: int in [-1, 1]:
		_side(s)
	var body := MeshInstance3D.new()
	body.name = "Panels"
	body.mesh = surface.commit()
	root.add_child(body)

	surface.clear()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_material(paint)
	var gate := MeshInstance3D.new()
	gate.name = "Tailgate"
	gate.position = HINGE * SIZE
	_box(Vector3(0, 0.2, 0), Vector3(1.47, 0.4, 0.088), WHITE)
	_box(Vector3(0, 0.32, -0.047), Vector3(0.266, 0.053, 0.019), BLACK)
	_wordmark(0.16, -0.05, -1)
	gate.mesh = surface.commit()
	root.add_child(gate)

	for s: int in [-1, 1]:
		surface.clear()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(paint)
		_wheel(s)
		var wheel_mesh := surface.commit()
		for front in [true, false]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel_" + ("F" if front else "R") + ("L" if s > 0 else "R")
			wheel.position = Vector3(s * 0.82, 0.39, 1.67 if front else -1.42) * SIZE
			wheel.mesh = wheel_mesh
			root.add_child(wheel)
	return root


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	surface.set_uv(Vector2((PALETTE.find(tint) + 0.5) / PALETTE.size(), 0.5))
	surface.set_normal((c - a).cross(b - a).normalized())
	for v in [a, b, c, a, c, d]:
		surface.add_vertex(v * SIZE)


func _box(center: Vector3, size: Vector3, tint: Color) -> void:
	var h := size * 0.5
	for axis: int in [0, 1, 2]:
		var u := Vector3.ZERO
		var v := Vector3.ZERO
		u[(axis + 1) % 3] = h[(axis + 1) % 3]
		v[(axis + 2) % 3] = h[(axis + 2) % 3]
		for sign_x: int in [-1, 1]:
			var p := center
			p[axis] += h[axis] * sign_x
			_quad(p-u-v, p+u-v, p+u+v, p-u+v, tint)


func _shell() -> void:
	_box(Vector3(0, 0.43, 0), Vector3(1.22, 0.35, 4.92), BLACK)
	_box(Vector3(0, 0.69, 0.08), Vector3(1.3, 0.54, 5.04), SHADE)
	_box(Vector3(0, 0.81, 0.3), Vector3(1.78, 0.75, 2.17), WHITE)
	_box(Vector3(0, 0.815, 2.36), Vector3(1.778, 0.68, 0.44), WHITE)
	_box(Vector3(0, 0.66, -2.31), Vector3(1.78, 0.38, 0.62), WHITE)
	# Crown and chamfers of the bonnet.
	var a := Vector3(0.76, 1.225, 1.24)
	var b := Vector3(0.69, 1.155, 2.59)
	var mirror := Vector3(-1, 1, 1)
	_quad(a, b, b*mirror, a*mirror, WHITE)
	for s: int in [-1, 1]:
		var m := Vector3(s, 1, 1)
		_quad(a*m, b*m, Vector3(0.89*s, 1.155, 2.58), Vector3(0.89*s, 1.155, 1.24), WHITE)
		_box(Vector3(0.809*s, 1.01, -1.77), Vector3(0.16, 0.34, 1.69), WHITE)
		_box(Vector3(0.81*s, 1.185, -1.77), Vector3(0.17, 0.026, 1.7), TRIM)
		_box(Vector3(0.728*s, 0.965, -1.74), Vector3(0.02, 0.4, 1.56), BLACK)
	# Ribbed bed and front bulkhead.
	_box(Vector3(0, 0.88, -1.77), Vector3(1.46, 0.17, 1.61), BLACK)
	for i in range(-6, 7):
		_box(Vector3(i*0.11, 0.966, -1.76), Vector3(0.054, 0.016, 1.44), TRIM)
	_box(Vector3(0, 0.83, -0.875), Vector3(1.78, 0.71, 0.18), WHITE)


func _cab() -> void:
	# Windshield, rear glass, roof and pillars.
	var a := Vector3(0.821, 1.203, 1.35)
	var b := Vector3(0.692, 1.764, 0.793)
	var c := Vector3(0.692, 1.764, -0.766)
	var d := Vector3(0.821, 1.203, -0.938)
	var m := Vector3(-1, 1, 1)
	_quad(a, b, b*m, a*m, GLASS)
	_quad(c, d, d*m, c*m, GLASS)
	_quad(b, c, c*m, b*m, WHITE)
	_box(Vector3(0, 1.79, 0.01), Vector3(1.428, 0.056, 1.58), WHITE)
	_box(Vector3(0, 1.19, 0.16), Vector3(1.76, 0.045, 2.25), WHITE)
	_box(Vector3(0, 1.74, -0.794), Vector3(0.39, 0.037, 0.035), RED)
	for s: int in [-1, 1]:
		var side := Vector3(s, 1, 1)
		var edge := Vector3(s*0.06, 0, 0)
		_quad(a*side, b*side, b*side+edge, a*side+edge, WHITE)
		_quad(c*side, d*side, d*side+edge, c*side+edge, WHITE)
		_quad(a*side+edge, b*side+edge, c*side+edge, d*side+edge, WHITE)
		# Keep the glass coplanar with the taper, raised slightly off the doors.
		var bottom := Vector3(s*0.882, 1.239, 0)
		var top := Vector3(s*0.774, 1.708, 0)
		_quad(bottom+Vector3.BACK*1.234, top+Vector3.BACK*0.746,
			top-Vector3.BACK*0.642, bottom-Vector3.BACK*0.773, GLASS)
		var offset := Vector3(s*0.009, 0, 0.212)
		_quad(bottom+offset, top+offset, top+offset-Vector3.BACK*0.104,
			bottom+offset-Vector3.BACK*0.104, BLACK)


func _side(s: int) -> void:
	_box(Vector3(0.903*s, 0.372, 0.13), Vector3(0.18, 0.076, 2.11), TRIM)
	_box(Vector3(0.99*s, 0.386, 0.13), Vector3(0.012, 0.018, 2.08), STEEL)
	for z: float in [0.16, -0.78, 1.092]:
		_box(Vector3(0.891*s, 0.828, z), Vector3(0.005, 0.709, 0.011), Color("85888b"))
	for z: float in [0.318, -0.616]:
		_box(Vector3(0.908*s, 1.079, z), Vector3(0.047, 0.037, 0.165), BLACK)
	_box(Vector3(0.928*s, 1.276, 1.04), Vector3(0.17, 0.058, 0.09), BLACK)
	_box(Vector3(1.002*s, 1.344, 1.024), Vector3(0.213, 0.129, 0.124), TRIM)
	_box(Vector3(1.002*s, 1.35, 0.96), Vector3(0.173, 0.087, 0.008), STEEL)
	_box(Vector3(0.903*s, 1.057, 1.244), Vector3(0.016, 0.036, 0.128), TRIM)
	for z: float in [-1.42, 1.67]:
		var center := Vector3(s*0.89, 0.39, z)
		for i in range(10):
			var a := _arc(i*PI/10)
			var b := _arc((i+1)*PI/10)
			var lip := Vector3(s*0.079, 0, 0)
			var inside := Vector3(-s*0.281, 0, 0)
			var p := center+a*0.48
			var q := center+b*0.48
			var r := center+a*0.583
			var t := center+b*0.583
			_quad(p+lip, q+lip, t, r, TRIM)
			_quad(p+lip, q+lip, q+inside, p+inside, BLACK)
			var high := 1.18 if z < 0 else 1.155
			_quad(r, t, Vector3(t.x, high, t.z), Vector3(r.x, high, r.z), WHITE)
		_box(Vector3(s*0.818, 0.315, z-0.482), Vector3(0.265, 0.267, 0.033), BLACK)


func _arc(angle: float) -> Vector3:
	return Vector3(0, sin(angle), cos(angle))


func _front() -> void:
	_box(Vector3(0, 0.542, 2.535), Vector3(1.827, 0.254, 0.202), WHITE)
	_box(Vector3(0, 0.412, 2.519), Vector3(1.793, 0.123, 0.228), BLACK)
	_box(Vector3(0, 0.431, 2.608), Vector3(0.98, 0.099, 0.078), STEEL)
	_box(Vector3(0, 0.545, 2.636), Vector3(0.413, 0.123, 0.037), BLACK)
	_box(Vector3(0, 0.899, 2.594), Vector3(0.854, 0.479, 0.074), BLACK)
	for i in range(6):
		_box(Vector3(0, 0.703+i*0.055, 2.636), Vector3(0.86, 0.009, 0.012), TRIM)
	for s: int in [-1, 1]:
		_quad(Vector3(s*0.371, 1.14, 2.643), Vector3(s*0.52, 0.939, 2.636),
			Vector3(s*0.518, 0.673, 2.636), Vector3(s*0.378, 0.66, 2.643), BLACK)
		_box(Vector3(s*0.694, 1.026, 2.583), Vector3(0.389, 0.157, 0.048), TRIM)
		_box(Vector3(s*0.69, 1.048, 2.612), Vector3(0.294, 0.036, 0.022), LAMP)
		_box(Vector3(s*0.779, 1.012, 2.611), Vector3(0.078, 0.086, 0.023), STEEL)
		_box(Vector3(s*0.797, 0.727, 2.596), Vector3(0.177, 0.133, 0.063), BLACK)
		_box(Vector3(s*0.802, 0.729, 2.631), Vector3(0.067, 0.058, 0.012), STEEL)
	_box(Vector3(-0.357, 0.852, 2.648), Vector3(0.065, 0.035, 0.009), RED)
	_wordmark(1.063, 2.654, 1)


func _tail() -> void:
	_box(Vector3(0, 0.70, -2.603), Vector3(1.756, 0.24, 0.088), WHITE)
	_box(Vector3(0, 0.487, -2.569), Vector3(1.843, 0.163, 0.176), TRIM)
	_box(Vector3(0, 0.501, -2.655), Vector3(0.389, 0.106, 0.01), SHADE)
	for s: int in [-1, 1]:
		_box(Vector3(s*0.822, 0.932, -2.589), Vector3(0.153, 0.401, 0.14), RED)
		_box(Vector3(s*0.822, 0.946, -2.593), Vector3(0.158, 0.068, 0.142), LAMP)


func _wordmark(y: float, z: float, side: int) -> void:
	# Five rows of three bits per letter.
	var letters := [[7,2,2,2,2], [7,5,5,5,7], [5,5,2,2,2],
		[7,5,5,5,7], [7,2,2,2,2], [7,5,7,5,5]]
	var unit := 0.016 if side > 0 else 0.024
	for i in range(6):
		for row in range(5):
			for col in range(3):
				if int(letters[i][row]) & (4 >> col):
					var center := Vector3(side*(i*4+col-11)*unit, y+(2-row)*unit, z)
					var u := Vector3.RIGHT * unit * 0.5
					var v := Vector3.UP * unit * 0.5
					_quad(center-u-v, center+u-v, center+u+v, center-u+v, STEEL if side > 0 else TRIM)


func _wheel(s: int) -> void:
	var out := Vector3.RIGHT * s
	var profile := [Vector2(-0.133, 0.22), Vector2(-0.133, 0.35),
		Vector2(-0.107, 0.39), Vector2(0.107, 0.39), Vector2(0.133, 0.35),
		Vector2(0.133, 0.241), Vector2(0.137, 0.22), Vector2(0.122, 0.208),
		Vector2(0.092, 0.175), Vector2(0.092, 0.001)]
	for i in range(24):
		var a := _arc(i*TAU/24)
		var b := _arc((i+1)*TAU/24)
		for j in range(profile.size()-1):
			var p: Vector2 = profile[j]
			var q: Vector2 = profile[j+1]
			var color := RUBBER if j < 5 else TRIM
			if j == 5:
				color = Color("515459")
			elif j == 8:
				color = BLACK
			_quad(out*p.x+a*p.y, out*p.x+b*p.y, out*q.x+b*q.y, out*q.x+a*q.y, color)
		if i % 3 == 0:
			var lip := out*0.126
			_quad(lip+a*0.051, lip+b*0.054, lip+b*0.22, lip+a*0.22, Color("41454a"))
		_quad(out*0.134+a*0.001, out*0.134+b*0.001, out*0.134+b*0.066, out*0.134+a*0.066, TRIM)
		_quad(out*(-0.132)+a*0.001, out*(-0.132)+b*0.001, out*(-0.132)+b*0.221, out*(-0.132)+a*0.221, BLACK)
