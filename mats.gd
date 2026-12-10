class_name Mats
extends RefCounted
## Materiais procedurais com cache (instancias compartilhadas = menos memoria/draw state).

static var _cache: Dictionary = {}

static func _noise(freq: float, type: int, size: int = 256, normal: bool = false, bump: float = 2.0) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.noise_type = type as FastNoiseLite.NoiseType
	n.frequency = freq
	var t := NoiseTexture2D.new()
	t.noise = n
	t.width = size
	t.height = size
	t.seamless = true
	t.as_normal_map = normal
	t.bump_strength = bump
	return t

static func fruit(color: Color, rough: float = 0.4, pattern: String = "") -> StandardMaterial3D:
	var key := "f%s%s%s" % [color.to_html(), rough, pattern]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.5
	m.clearcoat_enabled = rough < 0.5
	m.clearcoat = 0.4
	var t := FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var f := 0.02
	if pattern == "cell":
		t = FastNoiseLite.TYPE_CELLULAR
		f = 0.03
	elif pattern == "rough":
		t = FastNoiseLite.TYPE_PERLIN
		f = 0.05
	m.albedo_texture = _noise(f, t, 128)
	m.normal_enabled = true
	m.normal_texture = _noise(f * 2.0, t, 128, true, 3.0)
	m.normal_scale = 0.6
	_cache[key] = m
	return m

static func plain(color: Color, rough: float = 0.8, metal: float = 0.0, emis: float = 0.0) -> StandardMaterial3D:
	var key := "p%s%s%s%s" % [color.to_html(), rough, metal, emis]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emis > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emis
	_cache[key] = m
	return m

static func wood(color: Color, stretch: Vector3 = Vector3(1, 6, 1)) -> StandardMaterial3D:
	var key := "w%s%s" % [color.to_html(), stretch]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	m.albedo_texture = _noise(0.012, FastNoiseLite.TYPE_PERLIN, 256)
	m.normal_enabled = true
	m.normal_texture = _noise(0.02, FastNoiseLite.TYPE_PERLIN, 256, true, 4.0)
	m.uv1_scale = stretch
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 2.0
	_cache[key] = m
	return m

static func glow(color: Color, energy: float = 2.0) -> StandardMaterial3D:
	return plain(color, 0.3, 0.0, energy)
