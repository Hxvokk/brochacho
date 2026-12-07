extends RefCounted
## Broad phase only: the callers still run the original distance and hit checks.

const CELL_SIZE := 64.0
var cells: Dictionary = {}
var spare: Array[Array] = []
var max_extent := 0.0


func rebuild(targets: Array) -> void:
	for bucket: Array in cells.values():
		bucket.clear()
		spare.append(bucket)
	cells.clear()
	max_extent = 0.0
	for i in targets.size():
		var target: Dictionary = targets[i]
		var cell := cell_at(target["pos"])
		if not cells.has(cell):
			cells[cell] = [] if spare.is_empty() else spare.pop_back()
		cells[cell].append(i)
		max_extent = maxf(max_extent, target["t"]["size"])


func cell_at(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x / CELL_SIZE), floori(pos.y / CELL_SIZE))


func query(center: Vector2, radius: float, indices: Array[int] = []) -> Array[int]:
	indices.clear()
	var extent := Vector2.ONE * (radius + max_extent + 0.001)
	var first := cell_at(center - extent)
	var last := cell_at(center + extent)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if cells.has(cell):
				indices.append_array(cells[cell])
	# Cell traversal is not hit order. Preserve enemy array order, then prop order.
	indices.sort()
	return indices
