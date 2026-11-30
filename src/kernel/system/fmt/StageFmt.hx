package kernel.system.fmt;

// i need to think this out better
typedef StageFmt = {
    name: String,
    characters: Array<KStageChar>
};

typedef KStageChar = {
    name:String,
    position:Array<Float>
}