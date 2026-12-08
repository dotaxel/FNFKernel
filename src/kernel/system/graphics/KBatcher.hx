package kernel.system.graphics;

import h3d.col.Bounds;
import h3d.Engine;
import h3d.Buffer;
import h3d.Indexes;
import h3d.mat.Texture;
import h3d.prim.Primitive;
import h3d.scene.Object;
import h3d.scene.Mesh;
import h3d.Vector;
import h3d.Vector4;
import h2d.Tile;
import hxd.BufferFormat;
import hxd.FloatBuffer;
import hxd.IndexBuffer;

// TODO: make this start with a smallest capacity

@:access(h2d.Tile)
class KBatcher extends Object {
	// x y z, nx ny nz, u v, r g b a
	static inline var FLOATS_PER_VERT:Int = 16;
	static inline var VERTS_PER_QUAD:Int = 4;
	static inline var TRIS_PER_QUAD:Int = 2;
	static inline var FLOATS_PER_QUAD:Int = FLOATS_PER_VERT * VERTS_PER_QUAD;

	var buffer:FloatBuffer;
	var vertCount:Int = 0;
	var quadCount:Int = 0;
	var capacity:Int = 8192;
	var insideBatch:Bool = false;

	var prim:KBatcherPrim;
	var mesh:Mesh;

	var minX = 0.;
	var minY = 0.;
	var minZ = 0.;
	var maxX = 0.;
	var maxY = 0.;
	var maxZ = 0.;

	public function new(tex:Texture, ?parent:Object) {
		super(parent);

		buffer = new FloatBuffer();
		buffer.grow(capacity * FLOATS_PER_QUAD);

		prim = new KBatcherPrim(capacity);

		// var mat = h3d.mat.Material.create();
		var mat = h3d.mat.Material.create(tex);
		mat.mainPass.addShader(new KBatcherShader());

		mat.mainPass.culling = None;
		mat.mainPass.depthWrite = false;
		mat.mainPass.depthTest = Always;
		mat.blendMode = Alpha;
		mat.mainPass.enableLights = false;

		// THIS FIXED THE MASSIVE MEMORY LEAK ON HLDX
		// WHY? NO FUCKING CLUE
		mat.receiveShadows = false;
		mat.castShadows = false;

		mesh = new Mesh(prim, mat, this);
	}

	public function beginBatch() {
		if (insideBatch)
			throw "already in batch";
		insideBatch = true;
		vertCount = 0;
		quadCount = 0;

		minX = minY = minZ = Math.POSITIVE_INFINITY;
		maxX = maxY = maxZ = Math.NEGATIVE_INFINITY;
	}

	public function uploadQuad(pos:Vector, scale:Vector, color:Vector4, colorOffset:Vector4, s:Tile) {
		if (!insideBatch)
			throw "not in batch";
		if (quadCount >= capacity)
			wtf();

		var x0 = pos.x + s.dx * scale.x;
		var y0 = pos.y + s.dy * scale.y;
		var x1 = x0 + s.width * scale.x;
		var y1 = y0 + s.height * scale.y;

		pushVertColorVec(x0, y0, pos.z, s.u, s.v, color, colorOffset);
		pushVertColorVec(x1, y0, pos.z, s.u2, s.v, color, colorOffset);
		pushVertColorVec(x0, y1, pos.z, s.u, s.v2, color, colorOffset);
		pushVertColorVec(x1, y1, pos.z, s.u2, s.v2, color, colorOffset);
		quadCount++;
	}

	public function uploadVertsBasic(verts:Array<Float>, color:Vector4, colorOffset:Vector4, sourceRect:Tile) {
		if (!insideBatch)
			throw "not in batch";
		if (quadCount >= capacity)
			wtf();

		pushVertColorVec(verts[0], verts[1], verts[2], sourceRect.u, sourceRect.v, color, colorOffset);
		pushVertColorVec(verts[3], verts[4], verts[5], sourceRect.u2, sourceRect.v, color, colorOffset);
		pushVertColorVec(verts[6], verts[7], verts[8], sourceRect.u, sourceRect.v2, color, colorOffset);
		pushVertColorVec(verts[9], verts[10], verts[11], sourceRect.u2, sourceRect.v2, color, colorOffset);
		quadCount++;
	}

	// x  y  z  u  v  r  g  b  a  or  og  ob  oa
	public function uploadVerts(verts:Array<Float>) {
		if (!insideBatch)
			throw "not in batch";
		if (quadCount >= capacity)
			wtf();

		var vertexTotal = Math.floor(verts.length / 13);
		var vertexIdx = 0;

		while (vertexIdx < vertexTotal) {
			final stride = vertexIdx * 13;
			pushVert(verts[stride + 0], verts[stride + 1], verts[stride + 2], verts[stride + 3], verts[stride + 4], verts[stride + 5], verts[stride + 6],
				verts[stride + 7], verts[stride + 8], verts[stride + 9], verts[stride + 10], verts[stride + 11], verts[stride + 12]);
			vertexIdx++;
		}

		quadCount += Math.floor(vertexTotal / VERTS_PER_QUAD);
	}

	// public function uploadVertsSparrow()

	public function endBatch() {
		if (!insideBatch)
			throw "not in batch";
		insideBatch = false;

		prim.setBounds(minX, minY, minZ, maxX, maxY, maxZ);
		prim.upload(buffer, vertCount, quadCount);
	}

	inline function pushVert(x:Float, y:Float, z:Float, u:Float, v:Float, r:Float, g:Float, b:Float, a:Float, or:Float, og:Float, ob:Float, oa:Float) {
		var i = vertCount * FLOATS_PER_VERT;

		if (x < minX)
			minX = x;
		if (x > maxX)
			maxX = x;
		if (y < minY)
			minY = y;
		if (y > maxY)
			maxY = y;
		if (z < minZ)
			minZ = z;
		if (z > maxZ)
			maxZ = z;

		// position
		buffer[i] = x;
		buffer[i + 1] = y;
		buffer[i + 2] = z;
		// normals
		buffer[i + 3] = 0.0;
		buffer[i + 4] = 0.0;
		buffer[i + 5] = 1.0;
		// uv
		buffer[i + 6] = u;
		buffer[i + 7] = v;
		// color
		buffer[i + 8] = r;
		buffer[i + 9] = g;
		buffer[i + 10] = b;
		buffer[i + 11] = a;
		// color offset
		buffer[i + 12] = or;
		buffer[i + 13] = og;
		buffer[i + 14] = ob;
		buffer[i + 15] = oa;

		vertCount++;
	}

	inline function pushVertColorVec(x:Float, y:Float, z:Float, u:Float, v:Float, c:Vector4, o:Vector4) {
		var i = vertCount * FLOATS_PER_VERT;

		if (x < minX)
			minX = x;
		if (x > maxX)
			maxX = x;
		if (y < minY)
			minY = y;
		if (y > maxY)
			maxY = y;
		if (z < minZ)
			minZ = z;
		if (z > maxZ)
			maxZ = z;

		// position
		buffer[i] = x;
		buffer[i + 1] = y;
		buffer[i + 2] = z;
		// normals
		buffer[i + 3] = 0.0;
		buffer[i + 4] = 0.0;
		buffer[i + 5] = 1.0;
		// uv
		buffer[i + 6] = u;
		buffer[i + 7] = v;
		// color
		buffer[i + 8] = c.x;
		buffer[i + 9] = c.y;
		buffer[i + 10] = c.z;
		buffer[i + 11] = c.w;
		// color offset
		buffer[i + 12] = o.x;
		buffer[i + 13] = o.y;
		buffer[i + 14] = o.z;
		buffer[i + 15] = o.w;

		vertCount++;
	}

	function wtf() {
		throw "tf bru";
	}

	override function onRemove() {
		super.onRemove();

		prim.dispose();
	}
}

private class KBatcherShader extends hxsl.Shader {
	static var SRC = {
		@input var input:{
			var color:Vec4;
			var offset:Vec4;
		};
		var pixelColor:Vec4;
		function fragment() {
			pixelColor = vec4(pixelColor.rgb * input.color.rgb + input.offset.rgb * pixelColor.a, pixelColor.a * input.color.a + input.offset.a);
		}
	};
}

@:access(h3d.Engine)
private class KBatcherPrim extends Primitive {
	static final FORMAT:BufferFormat = BufferFormat.make([
		{
			name: "position",
			type: DVec3
		},
		{
			name: "normal",
			type: DVec3
		},
		{
			name: "uv",
			type: DVec2
		},
		{
			name: "color",
			type: DVec4
		},
		{
			name: "offset",
			type: DVec4
		},
	]);

	var gpuVerts:Buffer;
	var gpuIdx:Indexes;
	var trisCount:Int = 0;
	var maxQuads:Int;
	var bounds:Bounds;

	public function new(maxQuads:Int) {
		this.maxQuads = maxQuads;

		gpuVerts = new Buffer(maxQuads * 4, FORMAT, [Dynamic]);
		bounds = new Bounds();

		var idx = new IndexBuffer();
		for (q in 0...maxQuads) {
			var o = q * 4;
			idx.push(o);
			idx.push(o + 1);
			idx.push(o + 2);
			idx.push(o + 2);
			idx.push(o + 1);
			idx.push(o + 3);
		}
		gpuIdx = Indexes.alloc(idx);
	}

	public function upload(cpu:FloatBuffer, verts:Int, quads:Int) {
		trisCount = quads * 2;
		if (verts > 0)
			gpuVerts.uploadFloats(cpu, 0, verts);
	}

	override function alloc(engine:Engine) {}

	override function render(engine:Engine) {
		if (trisCount == 0)
			return;
		engine.renderIndexed(gpuVerts, gpuIdx, 0, trisCount);
	}

	override function dispose() {
		if (gpuVerts != null) {
			gpuVerts.dispose();
			gpuVerts = null;
		}
		if (gpuIdx != null) {
			gpuIdx.dispose();
			gpuIdx = null;
		}
		super.dispose();
	}

	public function setBounds(minx, miny, minz, maxx, maxy, maxz) {
		bounds.xMin = minx;
		bounds.yMin = miny;
		bounds.zMin = minz;
		bounds.xMax = maxx;
		bounds.yMax = maxy;
		bounds.zMax = maxz;
	}

	override function getBounds():Bounds {
		return bounds;
	}

	static inline var TRIS_PER_QUAD = 2;
}
