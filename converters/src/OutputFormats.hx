package;

import haxe.DynamicAccess;

// stage fmt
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
	@:default("") @:optional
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
	@:default(0) @:optional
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

// character fmt
typedef KCharacterData = {
	var name:String;

	var frames:KCharacterFrames;
	var animations:Array<KSpriteAnimationData>;

	@:optional @:default({})
	var healthIcon:KCharacterHealthIcon;

	@:default(["idle"]) @:optional
	var idleLoop:Array<String>;

	@:default(1) @:optional
	var scale:Float;
	@:default(false) @:optional
	var flip:Bool;
	@:default(true) @:optional
	var antialiasing:Bool;

	@:default({x: 0, y: 0, z: 0}) @:optional
	var position:KVec3;
	@:default({x: 0, y: 0, z: 0}) @:optional
	var cameraOffsets:KVec3;
}

typedef KCharacterHealthIcon = {
	@:optional
	var id:String;
	@:default(false) @:optional
	var flip:Bool;
	@:default(1) @:optional
	var scale:Float;
	@:default({x: 0, y: 0}) @:optional
	var offsets:KVec2;
}

typedef KCharacterFrames = {
	var type:KCharacterAssetType;
	var assets:Array<String>;
}

enum abstract KCharacterAssetType(String) from String {
	public var SPARROW:String = "sparrow";
	public var ANIMATE:String = "animate";
}

typedef KVec2 = {
	@:default(0) @:optional
	var x:Float;
	@:default(0) @:optional
	var y:Float;
}

typedef KVec3 = KVec2 & {
	@:default(0) @:optional
	var z:Float;
}

typedef KSpriteAnimationData = {
	var name:String;
	var prefix:String;

	@:optional
	var indices:Array<Int>;

	@:default(24) @:optional
	var fps:Int;
	@:default(true) @:optional
	var loop:Bool;

	@:default({x: 0, y: 0}) @:optional
	var offsets:KVec2;
}

// chart

typedef KChartData = {
	displayName:String,
	bpm:Float,
	speed:Float,
	vocals:KVocals,
	stage:String,

	characters:Array<String>,
	strumlines:Array<KStrumLine>,
	events:Array<KChartEvent>
}

enum abstract KVocals(String) to String {
	public var NONE:KVocals = "none";
	public var SINGLE:KVocals = "single";
	public var SPLIT_BY_ROLE:KVocals = "split_by_role";
	public var SPLIT_BY_SINGER:KVocals = "split_by_singer";
}

enum abstract KStrumLineRole(String) to String {
	public var OPPONENT:KStrumLineRole = "opponent";
	public var PLAYER:KStrumLineRole = "player";
	public var EXTRA:KStrumLineRole = "extra";
}

typedef KChartEvent = {
	event:String,
	time:Float,
	data:DynamicAccess<Dynamic>
}

typedef KStrumLine = {
	singers:Array<String>,
	role:KStrumLineRole,
	visible:Bool,
	pivot:Float,
	spacing:Float,
	notes:Array<KNote>
}

typedef KNote = {
	time:Float,
	length:Float,
	lane:Int
}
