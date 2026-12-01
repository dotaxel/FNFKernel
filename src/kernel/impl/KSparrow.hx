package kernel.impl;

import h2d.col.Point;
import h3d.mat.Texture;
import haxe.xml.Access;
import hxd.res.Any;
import h2d.Tile;
import haxe.ds.StringMap;
import haxe.ds.ArraySort;

using StringTools;

class KSparrowFrame extends Tile
{
    public var name:String;

    public var offset:Point;
    public var sourceSize:Point;

    public var rotated:Bool = false;

    public var displayWidth(get, never):Float;
    public var displayHeight(get, never):Float;

    inline function get_displayWidth():Float
        return rotated ? height : width;

    inline function get_displayHeight():Float
        return rotated ? width : height;
}

class KSparrow
{
    static var emptyTex:Texture;

    public var tex:Texture;

    public var animationTable:StringMap<KSparrowFrame>;
    public var animationArray:Array<KSparrowFrame>;

    var prefixCache:StringMap<Array<KSparrowFrame>>;

    public function new(textureRes:Any, xmlRes:Any)
    {
        tex = textureRes.toTexture();
        final data = new Access(Xml.parse(xmlRes.toText()).firstElement());

        animationTable = new StringMap<KSparrowFrame>();
        animationArray = [];
        prefixCache = new StringMap<Array<KSparrowFrame>>();

        if (emptyTex == null)
            emptyTex = Texture.fromColor(0x000000, 0.);

        // mayormente biene de aqui
        // https://github.com/HaxeFlixel/flixel/blob/c32ab91babccfff4515665db3358168af70496c6/flixel/graphics/frames/FlxAtlasFrames.hx#L253-L302
        for (texture in data.nodes.SubTexture)
        {
            if (!texture.has.width && texture.has.w)
                throw "Sparrow v1 is not supported, use Sparrow v2";

            var name = texture.att.name;
            var trimmed = texture.has.frameX;
            var rotated = (texture.has.rotated && texture.att.rotated == "true");
            var flipX = (texture.has.flipX && texture.att.flipX == "true");
            var flipY = (texture.has.flipY && texture.att.flipY == "true");

            var rectX = Std.parseFloat(texture.att.x);
            var rectY = Std.parseFloat(texture.att.y);
            var rectW = Std.parseFloat(texture.att.width);
            var rectH = Std.parseFloat(texture.att.height);

            var sizeX = trimmed ? Std.parseFloat(texture.att.frameX) : 0;
            var sizeY = trimmed ? Std.parseFloat(texture.att.frameY) : 0;
            var sizeW = trimmed ? Std.parseFloat(texture.att.frameWidth) : rectW;
            var sizeH = trimmed ? Std.parseFloat(texture.att.frameHeight) : rectH;

            var offset = new Point(-sizeX, -sizeY);
            var sourceSize = new Point(sizeW, sizeH);

            if (rotated && !trimmed)
                sourceSize.set(sizeH, sizeW);

            if (rectW == 0 || rectH == 0)
            {
                var frame = new KSparrowFrame(emptyTex, 0, 0, 1, 1, offset.x, offset.y);
                frame.sourceSize = sourceSize;
                frame.name = name;
                frame.offset = offset;

                appendFrame(frame);
                continue;
            }

            var frame = rotated
                ? new KSparrowFrame(tex, rectX, rectY, rectW, rectH)
                : new KSparrowFrame(tex, rectX, rectY, rectW, rectH, offset.x, offset.y);

            frame.name = name;
            frame.offset = offset;
            frame.sourceSize = sourceSize;
            frame.rotated = rotated;
            frame.xFlip = flipX;
            frame.yFlip = flipY;

            appendFrame(frame);
        }
    }

    public function exists(id:String)
        return animationTable.exists(id);

    public function getByName(id:String)
        return animationTable.get(id);

    public function appendFrame(frame:KSparrowFrame)
    {
        animationTable.set(frame.name, frame);
        animationArray.push(frame);
    }

    public function getByPrefix(prefix:String):Array<KSparrowFrame>
    {
        var cached = prefixCache.get(prefix);
        if (cached != null)
            return cached;

        var found:Array<KSparrowFrame> = [];
        for (frame in animationArray)
        {
            if (frame.name != null && frame.name.startsWith(prefix))
                found.push(frame);
        }

        if (found.length > 0)
        {
            final name = found[0].name;
            final postIndex = name.indexOf(".", prefix.length);
            final suffixLength = name.length - (postIndex == -1 ? name.length : postIndex);
            final prefixLength = prefix.length;

            ArraySort.sort(found, (a, b) -> sortOrder(a.name, prefixLength, suffixLength) - sortOrder(b.name, prefixLength, suffixLength));
        }

        prefixCache.set(prefix, found);
        return found;
    }

    static inline function sortOrder(name:String, prefixLength:Int, suffixLength:Int):Int
    {
        final num:Null<Int> = Std.parseInt(name.substring(prefixLength, name.length - suffixLength));
        return if (num == null) 0 else (num > 0) ? num : -num;
    }

    public static function fromPath(path:String)
    {
        return new KSparrow(Assets.rImages(path + ".png"), Assets.rImages(path + ".xml"));
    }
}
