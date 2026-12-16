package;

typedef KCharacterData = {
	name:String,

	scale:Float,
	flip:Bool,
	antialiasing:Bool,

	positionOffsets:Array<Float>,
	cameraOffsets:Array<Float>,

	animations:Array<KCharAnimation>,
	assets:Array<KCharacterAsset>
}

typedef KCharacterAsset = {
	path:String,
	type:KSpriteAssetType
}

typedef KCharAnimation = {
	name:String,

	?prefix:String,
	?indices:Array<Int>,

	fps:Int,
	loop:Bool,

	?offsets:Array<Int>
}

enum abstract KSpriteAssetType(String) from String {
	public var SPARROW:String = "sparrow";
	public var ANIMATE_ATLAS:String = "animateatlas";
}
