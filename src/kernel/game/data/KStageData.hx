package kernel.game.data;

typedef KStageData = {
	name:String,
	props:Array<KStageProp>,
	characters:Array<KStageChar>,

	zoom:Float
};

typedef KStageProp = {
	name:String,

	// xyz
	position: Array<Float>,
	scale: Array<Float>,
	rotation: Array<Float>,

	// xy
	parallax: Array<Float>,

	flipX:Bool,
	flipY:Bool,

	blend:String,
	color:Int,
	alpha:Float,

	type: KStagePropType,
	asset:KStagePropAsset
};

typedef KStageChar = {
	name:String,

	// xyz
	cameraOffsets:Array<Float>,
	position:Array<Float>,
	scale: Array<Float>,
	rotation: Array<Float>,

	// xy
	parallax: Array<Float>,

	alpha:Float,
}

typedef KStagePropAsset = {
      path: String,
      type: KStagePropAssetType
}
enum abstract KStagePropAssetType(String) from String {
	public final TEXTURE:String = "texture";
	public final SPARROW:String = "sparrow";
	// TODO: maybe?
	// public final MODEL_OBJ:String = "model_obj";
	// public final MODEL_FBX:String = "model_fbx";
}
enum abstract KStagePropType(String) from String {
	public final BOPPPER:String = "bopper";
	public final PROP:String = "prop";
	// TODO: maybe?
	// public final MODEL_OBJ:String = "model_obj";
	// public final MODEL_FBX:String = "model_fbx";
}
