package kernel.game.notes.mod.mods;

// TODO: pass this to MMod fn, so you cant mess the sample pass
// TODO: make ReadOnlyMacro.hx (automate this)
abstract MModInputView(MModInput) from MModInput
{

}
typedef MModInput = {
	// Mod input(s)
	inputs:Array<Float>,

	// The visual Y distance beetween the receptor and the note
	//  Only accels mods should modify this, others should fw the yPos
	// This is like the fYOffset on stepmania
	yDistance:Float,

	// Note data
	nTime:Float,
	nLength:Float,
	nProgress:Float,
	nColumn:Int,
	nPlayer:Int,

	// Music data
	mTime:Float,
	mBPM:Float,
	mStep:Float,
	mBeat:Float,
	mBar:Float,

	// Song data
	sSpeed:Float,

	// Some more helpful data
	dTotalColumns:Int,

	// Default/base column position
	baseX:Float,
	baseY:Float
}

typedef MModOutput = {
    ?x:Float,
    ?y:Float,
    ?z:Float,

    ?r:Float,
    ?g:Float,
    ?b:Float,
    ?a:Float,

    ?or:Float,
    ?og:Float,
    ?ob:Float,
    ?oa:Float,

    ?rx:Float,
    ?ry:Float,
    ?rz:Float,

    ?sx:Float,
    ?sy:Float,

    ?skx:Float,
    ?sky:Float
}
