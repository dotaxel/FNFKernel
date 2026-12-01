package kernel.system.interfaces;

import h3d.Vector;
import kernel.system.graphics.shaders.K3SpriteShader;

interface IKSprite {
	public var kOffset:Vector;
	public var kScale:Vector;
	public var kParallax:Vector;

    public var kPivot:Vector;

    public var flipX:Bool;
    public var flipY:Bool;

	public var shader:K3SpriteShader;
}