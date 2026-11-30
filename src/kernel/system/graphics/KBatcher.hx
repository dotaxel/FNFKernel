package kernel.system.graphics;

import h3d.shader.VertexColorAlpha;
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
	static inline var FLOATS_PER_VERT:Int = 12;
	static inline var VERTS_PER_QUAD:Int = 4;
	static inline var TRIS_PER_QUAD:Int = 2;
	static inline var FLOATS_PER_QUAD:Int = FLOATS_PER_VERT * VERTS_PER_QUAD;

	var buffer:FloatBuffer;
	var vertCount:Int = 0;
	var quadCount:Int = 0;
	var capacity:Int = 65536;
	var insideBatch:Bool = false;

	var prim:KBatcherPrim;
	var mesh:Mesh;

	public function new(tex:Texture, ?parent:Object) {
		super(parent);

		buffer = new FloatBuffer();
		buffer.grow(capacity * FLOATS_PER_QUAD);

		prim = new KBatcherPrim();

		var mat = h3d.mat.Material.create(tex);
		mat.mainPass.addShader(new VertexColorAlpha());

		mat.mainPass.culling = None;
		mat.mainPass.depthWrite = false;
		mat.mainPass.depthTest = Always;
		mat.blendMode = Alpha;

		mat.mainPass.enableLights = false;

		mesh = new Mesh(prim, mat, this);
	}

	public function beginBatch() {
		if (insideBatch)
			throw "already in batch";
		insideBatch = true;
		vertCount = 0;
		quadCount = 0;
	}

	public function uploadQuad(pos:Vector, scale:Vector, color:Vector4, s:Tile) {
		if (!insideBatch)
			throw "not in batch";
		if (quadCount >= capacity)
			wtf();

		var x0 = pos.x + s.dx * scale.x;
		var y0 = pos.y + s.dy * scale.y;
		var x1 = x0 + s.width * scale.x;
		var y1 = y0 + s.height * scale.y;

		pushVert(x0, y0, 0, s.u, s.v, color);
		pushVert(x1, y0, 0, s.u2, s.v, color);
		pushVert(x0, y1, 0, s.u, s.v2, color);
		pushVert(x1, y1, 0, s.u2, s.v2, color);
		quadCount++;
	}

	public function uploadVerts(verts:Array<Float>, color:Vector4, sourceRect:Tile) {
		if (!insideBatch)
			throw "not in batch";
		if (quadCount >= capacity)
			wtf();

		pushVert(verts[0], verts[1], verts[2], sourceRect.u, sourceRect.v, color);
		pushVert(verts[3], verts[4], verts[5], sourceRect.u2, sourceRect.v, color);
		pushVert(verts[6], verts[7], verts[8], sourceRect.u, sourceRect.v2, color);
		pushVert(verts[9], verts[10], verts[11], sourceRect.u2, sourceRect.v2, color);
		quadCount++;
	}

	// public function uploadVertsSparrow()

	public function endBatch() {
		if (!insideBatch)
			throw "not in batch";
		insideBatch = false;

		prim.upload(buffer, vertCount, quadCount);
	}

	inline function pushVert(x:Float, y:Float, z:Float, u:Float, v:Float, c:Vector4) {
		var i = vertCount * FLOATS_PER_VERT;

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

@:access(h3d.Engine)
private class KBatcherPrim extends Primitive {
	static var BOUNDS:Bounds;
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
	]);

	var gpuVerts:Buffer;
	var gpuIdx:Indexes;
	var trisCount:Int = 0;
	var lastIdxQuads:Int = -1;

	public function new() {}

	public function upload(cpu:FloatBuffer, verts:Int, quads:Int) {
		trisCount = quads * TRIS_PER_QUAD;

		if (verts == 0) {
			trisCount = 0;
			return;
		}

		if (gpuVerts != null && !gpuVerts.isDisposed() && gpuVerts.vertices >= verts) {
			gpuVerts.uploadFloats(cpu, 0, verts);
		} else {
			if (gpuVerts != null && !gpuVerts.isDisposed())
				gpuVerts.dispose();
			gpuVerts = Buffer.ofSubFloats(cpu, verts, FORMAT, [Dynamic]);
		}

		if (lastIdxQuads != quads) {
			if (gpuIdx != null)
				gpuIdx.dispose();
			var idx = new IndexBuffer();
			idx.grow(quads * 6);
			for (q in 0...quads) {
				var o = q * 4;
				idx.push(o);
				idx.push(o + 1);
				idx.push(o + 2);
				idx.push(o + 2);
				idx.push(o + 1);
				idx.push(o + 3);
			}
			gpuIdx = Indexes.alloc(idx);
			lastIdxQuads = quads;
		}
	}

	override function alloc(engine:Engine) {}

	override function render(engine:Engine) {
		if (gpuVerts == null || gpuIdx == null || trisCount == 0)
			return;
		engine.renderIndexed(gpuVerts, gpuIdx);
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

	override function getBounds():Bounds {
		if (BOUNDS == null) {
			BOUNDS = new Bounds();
			BOUNDS.xMin = -1e9;
			BOUNDS.xMax = 1e9;
			BOUNDS.yMin = -1e9;
			BOUNDS.yMax = 1e9;
			BOUNDS.zMin = -1e9;
			BOUNDS.zMax = 1e9;
		}
		return BOUNDS;
	}

	static inline var TRIS_PER_QUAD = 2;
}
