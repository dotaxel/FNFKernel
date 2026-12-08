package kernel.system.util;

import hxd.Math as HMath;

@:publicFields
class KMath {
    inline static function matchOrthoZ(fovY:Float)
        return Main.HHEIGHT / Math.tan(HMath.degToRad(fovY * .5));

    inline static function zoomToZ(zoom:Float, baseZ:Float)
        return baseZ / Math.max(0.0001, zoom);

    inline static function zoomToOffsetZ(zoom:Float, baseZ:Float)
        return zoomToZ(zoom, baseZ) - baseZ;
}