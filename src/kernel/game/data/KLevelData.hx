package kernel.game.data;

import kernel.game.data.KData;

typedef KLevelData = {
	@:default("Unknown")
	var name:String;
	@:default("ui/storymenu/levels/week1")
	var asset:String;
	@:default("Unknown")
	var description:String;
	@:default(["Bopeebo"])
	var songs:Array<String>;
	@:default("#F9CF51")
	var background:String;

	@:default([])
	var props:KLevelProps;
}

typedef KLevelProps = {
	var left:KLevelProp;
	@:optional var middle:KLevelProp;
	@:optional var right:KLevelProp;
}

typedef KLevelProp = {
	@:default("bf")
	var asset:String;

	@:default([])
	var animations:Array<KSpriteAnimationData>;

	@:optional @:default({x: 0, y: 0})
	var offsets:KVec2;
	@:optional @:default({x: 0, y: 0})
	var scale:KVec2;
	@:optional @:default(1)
	var alpha:Float;
}
