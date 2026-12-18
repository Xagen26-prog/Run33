class_name LayerBaker
extends RefCounted
## Bakes static procedural layers into textures once at startup.
## The GPU then draws a few textured quads instead of thousands of
## draw commands every frame (the main reason for low FPS on phones).

const MAX_CHUNK_PX := 1600


class TiledDraw extends Node2D:
	## Draws one baked tile repeated over a bigger world rect.
	var tex: Texture2D
	var draw_rect := Rect2()

	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

	func _draw() -> void:
		if tex != null:
			draw_texture_rect(tex, draw_rect, true)


## Bakes `maker` drawing inside `world_rect` at `bake_scale` pixels per unit.
## Returns a Node2D with texture chunks. If rendering is not available
## (headless / dummy renderer), returns the original node draw as fallback.
static func bake(host: Node, maker: Callable, world_rect: Rect2, bake_scale: float) -> Node2D:
	var holder := Node2D.new()
	holder.name = "Baked"
	var step := float(MAX_CHUNK_PX) / bake_scale
	var x := world_rect.position.x
	var end_x := world_rect.end.x
	while x < end_x - 0.5:
		var w := minf(step, end_x - x)
		var px_w := maxi(1, int(ceil(w * bake_scale)))
		var px_h := maxi(1, int(ceil(world_rect.size.y * bake_scale)))
		var vp := SubViewport.new()
		vp.size = Vector2i(px_w, px_h)
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.gui_disable_input = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		host.add_child(vp)
		var layer: Node2D = maker.call()
		vp.add_child(layer)
		layer.scale = Vector2(bake_scale, bake_scale)
		layer.position = -Vector2(x, world_rect.position.y) * bake_scale
		var img: Image = null
		for _attempt in 3:
			await RenderingServer.frame_post_draw
			img = vp.get_texture().get_image()
			if img != null and not img.is_empty():
				break
		vp.queue_free()
		if img == null or img.is_empty():
			holder.queue_free()
			var plain := Node2D.new()
			plain.name = "Procedural"
			plain.add_child(maker.call())
			return plain
		var tex := ImageTexture.create_from_image(img)
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.centered = false
		sprite.position = Vector2(x, world_rect.position.y)
		sprite.scale = Vector2(1.0 / bake_scale, 1.0 / bake_scale)
		holder.add_child(sprite)
		x += w
	return holder


## Bakes one repeating tile and repeats it across `total_rect`.
static func bake_tiled(host: Node, maker: Callable, tile_rect: Rect2, total_rect: Rect2, bake_scale: float) -> Node2D:
	var holder := Node2D.new()
	holder.name = "BakedTiled"
	var px_w := maxi(1, int(ceil(tile_rect.size.x * bake_scale)))
	var px_h := maxi(1, int(ceil(tile_rect.size.y * bake_scale)))
	var vp := SubViewport.new()
	vp.size = Vector2i(px_w, px_h)
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.gui_disable_input = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	host.add_child(vp)
	var layer: Node2D = maker.call()
	vp.add_child(layer)
	layer.scale = Vector2(bake_scale, bake_scale)
	layer.position = -tile_rect.position * bake_scale
	var img: Image = null
	for _attempt in 3:
		await RenderingServer.frame_post_draw
		img = vp.get_texture().get_image()
		if img != null and not img.is_empty():
			break
	vp.queue_free()
	if img == null or img.is_empty():
		holder.queue_free()
		var plain := Node2D.new()
		plain.name = "Procedural"
		plain.add_child(maker.call())
		return plain
	var draw := TiledDraw.new()
	draw.tex = ImageTexture.create_from_image(img)
	draw.draw_rect = total_rect
	holder.add_child(draw)
	return holder
