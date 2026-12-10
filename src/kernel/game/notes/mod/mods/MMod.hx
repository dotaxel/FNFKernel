package kernel.game.notes.mod.mods;

import kernel.game.notes.mod.mods.MModIO;
import kernel.game.notes.mod.mods.MModType;

typedef MMod = {
	// Name of the modifier
	name:String,
	type: MModType,

	fn: (MModInput, MModOutput)->MModOutput,

	entries:Array<String>,
	?defaultValues:Array<Float>,

	?properties:Array<Float>,
	?updateFn:(Float) -> Void,

	/**
	 * Extra field to register aliases.
	 * This can be done separately with `ValueRegistry`.
	 */
	?aliases:Map<String, String>,

	?__entriesID:Array<Int>,
	?__aliasesID:Map<Int, Int>
}
