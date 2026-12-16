package kernel.game.data;

// i need to think this out better
typedef KStageData = {
    name: String,
    characters: Array<KStageChar>
};

typedef KStageChar = {
    name:String,
    position:Array<Float>
}
