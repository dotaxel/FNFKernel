package kernel.game.data;

typedef KCharacterData = {
	name:String,

	scale:Float,
	flip:Bool,
	antialiasing:Bool,

	position:Array<Float>,
	cameraOffsets:Array<Float>,

	idleLoop:Array<String>,
	animations:Array<KCharAnimation>,
	assets:Array<KCharacterAsset>
}

typedef KCharacterAsset = {
	path:String,
	type:KCharacterAssetType
}

enum abstract KCharacterAssetType(String) from String {
	public var SPARROW:String = "sparrow";
	public var ANIMATE_ATLAS:String = "animateatlas";
}

typedef KCharAnimation = {
	name:String,

	?prefix:String,
	?indices:Array<Int>,

	fps:Int,
	loop:Bool,

	?offsets:Array<Int>
}
