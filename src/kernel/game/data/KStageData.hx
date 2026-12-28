package kernel.game.data;

import kernel.game.data.KData;

typedef KStageData = {
	var name:String;

	var props:Array<KStageProp>;
	var characters:Array<KStageChar>;

	@:default(1) @:optional
	var zoom:Float;
};

typedef KStageProp = {
	var name:String;

	var asset:KStagePropAsset;

	@:default([]) @:optional
	var animations:Array<KSpriteAnimationData>;
	@:default(null) @:optional
	var defaultAnimation:String;

	@:default(0) @:optional
	var danceEvery:Float;

	@:default(0) @:optional
	var zIndex:Int;

	@:default({x: 0, y: 0, z: 0})
	var position:KVec3;
	@:default({x: 0, y: 0, z: 0})
	var scale:KVec3;
	@:default({x: 0, y: 0, z: 0})
	var rotation:KVec3;

	@:default({x: 0, y: 0})
	var parallax:KVec2;

	@:default(true) @:optional
	var flipX:Bool;
	@:default(true) @:optional
	var flipY:Bool;

	@:default(0xFFFFFF) @:optional
	var color:Int;
	@:default(1) @:optional
	var alpha:Float;
};

typedef KStageChar = {
	var name:String;

	var position:KVec3;
	var scale:KVec3;
	var rotation:KVec3;

	var parallax:KVec2;

	var cameraOffsets:KVec3;
	var zIndex:Int;
}

typedef KStagePropAsset = {
	var path:String;
	var type:KStagePropAssetType;
}

enum abstract KStagePropAssetType(String) from String {
	public final SOLID:String = "solid";
	public final TEXTURE:String = "texture";
	public final SPARROW:String = "sparrow";
}
