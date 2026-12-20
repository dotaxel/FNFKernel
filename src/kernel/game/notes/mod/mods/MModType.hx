package kernel.game.notes.mod.mods;

enum abstract MModInputType(Int) from Int to Int {
	final POSITION:Int = 0x01;

	final SCALE:Int = 0x02;

	final COLOR:Int = 0x03;
}

enum MModType {
	// The final output overrides the input.
	OVERRIDE;

	// The final output warps/offsets the input.
	WARP;
}
