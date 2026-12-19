package;

import haxe.DynamicAccess;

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

// chart

typedef KChartData = {
    displayName:String,
    bpm:Float,
    speed:Float,
    vocals:KVocals,
    stage:String,

    characters:Array<String>,
    strumlines: Array<KStrumLine>,
    events:Array<KChartEvent>
}

enum abstract KVocals(String) to String
{
    public var NONE:KVocals = "none";
    public var SINGLE:KVocals = "single";
    public var SPLIT_BY_ROLE:KVocals = "split_by_role";
    public var SPLIT_BY_SINGER:KVocals = "split_by_singer";
}

enum abstract KStrumLineRole(String) to String
{
    public var OPPONENT:KStrumLineRole = "opponent";
    public var PLAYER:KStrumLineRole = "player";
    public var DJ:KStrumLineRole = "dj";
    public var EXTRA:KStrumLineRole = "extra";
}

typedef KChartEvent = {
    event: String,
    time: Float,
    data: DynamicAccess<Dynamic>
}
typedef KStrumLine = {
    singers:Array<String>,
    role: KStrumLineRole,
    visible:Bool,
    pivot:Float,
    spacing:Float,
    notes: Array<KNote>
}

typedef KNote = {
    time:Float,
    length:Float,
    lane:Int
}
