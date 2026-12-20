package kernel.game.data;

import kernel.game.data.KData;

typedef KCharacterData = {
	var name:String;

	var frames:KCharacterFrames;
	var animations:Array<KSpriteAnimationData>;

	@:optional @:default(["idle"])
	var idleLoop:Array<String>;

	@:optional @:default(1)
	var scale:Float;
	@:optional @:default(false)
	var flip:Bool;
	@:optional @:default(true)
	var antialiasing:Bool;

	@:optional @:default({ x: 0, y: 0, z: 0 })
	var position:KVec3;
	@:optional @:default({ x: 0, y: 0, z: 0 })
	var cameraOffsets:KVec3;
}

typedef KCharacterFrames = {
	var type:KCharacterAssetType;
	var assets:Array<String>;
}

enum abstract KCharacterAssetType(String) from String {
	public var SPARROW:String = "sparrow";
	public var ANIMATE:String = "animate";
}
