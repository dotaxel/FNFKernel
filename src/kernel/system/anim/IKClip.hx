package kernel.system.anim;

// an clip inside KAnimator
// its a interface so we can control behavior on spritesheets (sparrow, KSheetClip) and animate atlas (KAnimateClip)
interface IKClip {
	// num frames
	var length(get, never):Int;

	var framerate:Float;

	var loop:Bool;

	var loopPoint:Int;

	var flipX:Bool;
	var flipY:Bool;

	function getFrame(index:Int):KFrame;
}
