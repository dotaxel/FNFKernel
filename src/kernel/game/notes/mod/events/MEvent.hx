package kernel.game.notes.mod.events;

typedef MEvent = {
      kind: MEventKind,

	beat:Float,
	?length:Null<Float>,
	?easeFn: Null<(Float) -> Float>,

	column: Int,
	player: Int,

	mod: Int,
	value: Float,

	?active: Bool,
	// used if theres no last ev
	?lastV: Null<Float>,

	?last: Null<MEvent>,
	?next: Null<MEvent>
}

enum abstract MEventKind(Int) from Int {
	public final SET:Int = 0;
	public final EASE:Int = 1;

	// set add
	public final ACC:Int = 2;
	// ease add
	public final ADD:Int = 3;
}
