extends RefCounted
var observed:AetherglassMaterial
var fallback:=AetherglassMaterial.new()
var update:Callable
func configure(shared:AetherglassMaterial,local:AetherglassMaterial,callback:Callable) -> void:
    var source:=local if local!=null else (shared if shared!=null else fallback)
    if observed!=source:
        if observed!=null and observed.changed.is_connected(refresh):observed.changed.disconnect(refresh)
        observed=source
        observed.changed.connect(refresh)
    update=callback
    refresh()
func refresh() -> void:
    if update.is_valid():update.call(observed)
func release() -> void:
    if observed!=null and observed.changed.is_connected(refresh):observed.changed.disconnect(refresh)
    observed=null
