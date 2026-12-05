extends RefCounted

const ITEMS := [
		{"id": "sofa", "crop": Rect2(50, 300, 300, 150), "name": "Sofa", "cost": 3, "pos": Vector2(200, 380), "styles": ["Sunny", "Lagoon", "Rose"]},
		{"id": "rug", "crop": Rect2(35, 425, 320, 75), "name": "Rug", "cost": 2, "pos": Vector2(195, 470), "slot": Vector2(90, 468), "styles": ["Coral", "Teal", "Lilac"]},
		{"id": "table", "crop": Rect2(120, 440, 160, 75), "name": "Coffee table", "cost": 3, "pos": Vector2(200, 484), "slot": Vector2(215, 488), "styles": ["Oak", "Walnut"]},
		{"id": "lamp", "crop": Rect2(300, 230, 100, 220), "name": "Floor lamp", "cost": 3, "pos": Vector2(352, 330), "styles": ["Warm", "Blush"]},
		{"id": "curtains", "crop": Rect2(10, 40, 200, 250), "name": "Curtains", "cost": 4, "pos": Vector2(110, 150), "styles": ["Cream", "Sage", "Rose"]},
		{"id": "frames", "crop": Rect2(225, 55, 140, 125), "name": "Wall art", "cost": 4, "pos": Vector2(300, 110), "styles": ["Natural", "Dark"]},
		{"id": "shelf", "crop": Rect2(240, 120, 140, 85), "name": "Shelf", "cost": 5, "pos": Vector2(308, 165), "styles": ["Classic", "Bright"]},
		{"id": "plant", "crop": Rect2(0, 335, 80, 115), "name": "Plant stand", "cost": 3, "pos": Vector2(38, 390), "styles": ["Green", "Violet"]},
	]

const DEFS := [
	{"id": "living", "name": "Living room", "badge": "Cozy Corner", "bonus": 25, "needs": 0, "world": "cottage"},
	{"id": "kitchen", "name": "Kitchen", "badge": "Tea Time", "bonus": 25, "needs": 12, "world": "cottage"},
	{"id": "bedroom", "name": "Bedroom", "badge": "Sweet Dreams", "bonus": 30, "needs": 30, "world": "cottage"},
	{"id": "study", "name": "Study", "badge": "Quiet Nook", "bonus": 30, "needs": 45, "world": "cottage"},
	{"id": "garden", "name": "Garden", "badge": "Green Thumb", "bonus": 40, "needs": 60, "world": "cottage"},
]

const WORLDS := [
	{"id": "cottage", "name": "Cozy Cottage", "note": "Warm, homey rooms", "available": true},
	{"id": "seaside", "name": "Seaside Villa", "note": "4 rooms. Beach house style.", "available": false},
	{"id": "cabin", "name": "Mountain Cabin", "note": "Coming soon", "available": false},
]


static func all() -> Array:
	var out: Array = []
	for d in DEFS:
		var r: Dictionary = d.duplicate()
		r["items"] = ITEMS
		out.append(r)
	return out


static func room(id: String) -> Dictionary:
	for r in all():
		if r["id"] == id:
			return r
	return all()[0]


static func item(_room_id: String, item_id: String) -> Dictionary:
	for it in ITEMS:
		if it["id"] == item_id:
			return it
	return {}


static func style_count(room_id: String, item_id: String) -> int:
	return item(room_id, item_id)["styles"].size()


static func art_path(room_id: String, item_id: String, style: int) -> String:
	if item_id == "shell":
		return "res://art/rooms/%s/shell_0.svg" % room_id
	return "res://art/rooms/living/%s_%d.svg" % [item_id, style]
