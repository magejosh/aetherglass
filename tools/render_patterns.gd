extends SceneTree
## Run with the project's renderer after changing the stock patterns or tile layout.
const GALLERY := preload("res://demo/visualizers/gallery.tscn")
const PATH := "res://demo/visualizers/patterns.webp"

func _initialize() -> void:
    if DisplayServer.get_name() == "headless":
        push_error("The pattern sheet needs a rendering device.")
        quit(1)
        return
    _render.call_deferred()

func _render() -> void:
    var studio := GALLERY.instantiate()
    root.add_child(studio)
    studio.set_process(false)
    studio.source.paused = true
    studio.source.elapsed = 2.08
    studio.source.levels = Vector3(0.52, 0.38, 0.63)
    await RenderingServer.frame_post_draw
    var atlas: SubViewport = studio._atlas
    var page_size := atlas.size
    var sheet := Image.create_empty(page_size.x, page_size.y * studio._pages.size(), false, Image.FORMAT_RGBA8)
    for page in studio._pages.size():
        studio._show_page(page)
        for i in studio.tiles.size(): studio._fill_tile(i)
        studio._sheet.show()
        atlas.render_target_update_mode = SubViewport.UPDATE_ONCE
        await RenderingServer.frame_post_draw
        var image := atlas.get_texture().get_image()
        sheet.blit_rect(image, Rect2i(Vector2i.ZERO, page_size), Vector2i(0, page_size.y * page))
    var result := sheet.save_webp(PATH, true, 0.94)
    studio.queue_free()
    if result != OK:
        push_error(error_string(result))
        quit(1)
    else:
        print("Rendered ", studio.ORDER.size(), " samples into ", PATH)
        quit()
