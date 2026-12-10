package kernel.game.notes.mod.events;

typedef MEvent = {
	beat:Float,
	length:Float,
	easeFn: (Float) -> Float,

	column: Int,
	player: Int,

	mods: Array<Int>,
	values:Array<Float>
}

enum abstract MEventKind(Int) from Int {
	public final SET:Int = 0;
	public final EASE:Int = 1;

	// set add
	public final ACC:Int = 2;
	// ease add
	public final ADD:Int = 3;
}
