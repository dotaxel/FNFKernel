package kernel.game.notes.components;

import h3d.Matrix;
import kernel.scenes.Gameplay;
import kernel.game.notes.mod.Modman;
import h3d.scene.Object;
import h3d.scene.Mesh;
import kernel.system.graphics.KBatcher;
import h3d.Vector;
import h3d.Vector4;
import h2d.Tile;
import h3d.scene.RenderContext;
import kernel.impl.KSparrow;

// this class manages rendering and some of animatioon
// TODO: use KAnimator
// TODO: arrow paths render
// TODO: 3d mesh notes support ?
@:access(h2d.Tile)
class StrumLineRenderer extends Object {
	static final posVec:Vector = new Vector();
	static final scaleVec:Vector = new Vector();
	static final colorVec:Vector4 = new Vector4();
	static final colorOffVec:Vector4 = new Vector4();
	static final rotVec:Vector4 = new Vector4();
	static final vertexArray:Array<Float> = [
		0, 0,
		0, 0,
		0, 0,
		0, 0
	];

	var bMinimumRender:Array<Int>;

	var strumLine:StrumLine;
	var renderer:KBatcher;

	public function new(strumLine:StrumLine) {
		super(null);

		this.strumLine = strumLine;

		renderer = new KBatcher(strumLine.noteSkin.frames.tex);
		addChild(renderer);

		bMinimumRender = [for (i in 0...Constants.LANE_COUNT) 0];
	}

	override function emit(ctx:RenderContext) {
		super.emit(ctx);

		final clock = strumLine.clock;

		renderer.beginBatch();

		for (i => strum in strumLine.bStrum)
			drawStrum(strum);

		var notesRendered = 0;

		for (lane => notes in strumLine.bNotes)
			@:privateAccess {
			if (notes.length == 0)
				continue;

			// find minimum
			while (bMinimumRender[lane] < notes.length && notes[bMinimumRender[lane]].endTime - clock.getCurrentTime() < -0.5)
				bMinimumRender[lane]++;

			if (bMinimumRender[lane] >= notes.length)
				continue;

			var nIndex = bMinimumRender[lane];
			var curNote = notes[nIndex];

			while (nIndex < notes.length && notes[nIndex].time - clock.getCurrentTime() < 4) {
				curNote = notes[nIndex];
				drawNote(curNote);

				nIndex++;
				notesRendered++;
			}
		}

		renderer.endBatch();
	}

	inline function drawStrum(strum:Strum) {
		var tmr = strum.animTmr;

		final skin = strumLine.noteSkin;
		final seq = tmr == 0 ? skin.strumStatic[strum.lane] : (tmr > 0 ? skin.strumConfirm[strum.lane] : skin.strumPressed[strum.lane]);
		var frame = seq[Std.int((1 - Math.abs(tmr)) * (seq.length - 1))];

		final modSample = Modman.instance.mods.getTapSample(strum);

		// posVec.set(Util.calcNoteXPos(strum.lane, strumLine.data.spacing));
		posVec.set(modSample.x, modSample.y, modSample.z);
		scaleVec.set(Constants.NOTE_SCALE * modSample.sx, Constants.NOTE_SCALE * modSample.sy);
		rotVec.set(modSample.rx, modSample.ry, modSample.rz);

		colorVec.set(modSample.r, modSample.g, modSample.b, modSample.a);
		colorOffVec.set(modSample.or, modSample.og, modSample.ob, modSample.oa);

		// if (tmr > 0) {
		//	posVec.x -= 37 * Constants.NOTE_SCALE * modSample.sx;
		//	posVec.y -= 37 * Constants.NOTE_SCALE * modSample.sy;
		// }

		renderer.uploadQuad(posVec, scaleVec, colorVec, colorOffVec, rotVec, frame);
	}

	inline function drawNote(note:Note) {
		if (note.state == Done || note.state == Uncompleted)
			return;

		final colorMult = note.state == Missed ? 0.7 : 1;

		if (note.length > 0) {
			drawHold(note);
		}

		if (note.state == Holding)
			return;

		final modSample = Modman.instance.mods.getTapSample(note);

		// then draw note
		final frame = strumLine.noteSkin.noteFrames[note.lane];
		// posVec.set(Util.calcNoteXPos(note.lane, strumLine.data.spacing), Util.calcNoteYPos(note, strumLine.clock));
		posVec.set(modSample.x, modSample.y, modSample.z);
		scaleVec.set(Constants.NOTE_SCALE * modSample.sx, Constants.NOTE_SCALE * modSample.sy);
		rotVec.set(modSample.rx, modSample.ry, modSample.rz);

		colorVec.set(colorMult * modSample.r, colorMult * modSample.g, colorMult * modSample.b, modSample.a);
		colorOffVec.set(modSample.or, modSample.og, modSample.ob, modSample.oa);

		renderer.uploadQuad(posVec, scaleVec, colorVec, colorOffVec, rotVec, frame);
	}

	var _m = new Matrix();
	var _v0:Vector = new Vector();
	var _v1:Vector = new Vector();
	var _v2:Vector = new Vector();
	var _v3:Vector = new Vector();

	var verts:Array<Float> = [];

	inline function drawHold(note:Note) {
		final modSamples = Modman.instance.mods.getHoldSamples(note);
		final modSamplesLen = @:privateAccess Modman.instance.mods.holdSamplesLen;
		final colorMult:Float = note.state == Missed ? 0.7 : 1.;

		var frame = strumLine.noteSkin.holdBody[note.lane];
		var halfWidth = frame.width * 0.7 * .5;

		var i = 1;
		verts.resize(0);

		var grain = Gameplay.instance.audio.stepDuration / Constants.HOLD_MOD_GRAIN;
		var clip = note.state == Holding ? note.holdProgress : 0.;
		var totalSegs = modSamplesLen - 2;

		var left0X = 0.;
		var left0Y = 0.;
		var left0Z = 0.;
		var right0X = 0.;
		var right0Y = 0.;
		var right0Z = 0.;

		var left1X = 0.;
		var left1Y = 0.;
		var left1Z = 0.;
		var right1X = 0.;
		var right1Y = 0.;
		var right1Z = 0.;

		inline function pushVert(x, y, z, u, v, r:Float, g:Float, b:Float, a:Float, or:Float, og:Float, ob:Float, oa:Float) {
			verts.push(x);
			verts.push(y);
			verts.push(z);
			verts.push(u);
			verts.push(v);
			verts.push(r * colorMult);
			verts.push(g * colorMult);
			verts.push(b * colorMult);
			verts.push(a);
			verts.push(or * colorMult);
			verts.push(og * colorMult);
			verts.push(ob * colorMult);
			verts.push(oa);
		}
		inline function transformVec(x:Float, y:Float, z:Float, out:Vector) {
			out.set(x * _m._11 + y * _m._21 + z * _m._31, x * _m._12 + y * _m._22 + z * _m._32, x * _m._13 + y * _m._23 + z * _m._33);
		}

		while (i <= totalSegs) {
			final sample0 = modSamples[i - 1];
			final sample1 = modSamples[i];

			// calc normal
			var dx = sample1.x - sample0.x;
			var dy = sample1.y - sample0.y;
			var invLen = 1. / Math.sqrt(dx * dx + dy * dy);

			dx *= invLen * halfWidth * sample1.sx;
			dy *= invLen * halfWidth * sample1.sx;

			var lx = -dy;
			var ly = dx;
			var rx = dy;
			var ry = -dx;

			// twirl
			_m.identity();
			_m.rotate(0, hxd.Math.degToRad(sample1.ry), 0);

			// should i inline this? less allocations
			// final left = new Vector(nlx, nly);
			// final right = new Vector(nrx, nry);

			// final transformedLeft = left * _m;
			// final transformedRight = right * _m;
			// yep
			transformVec(lx, ly, 0, _v0);
			transformVec(rx, ry, 0, _v1);

			left0X = _v0.x + sample1.x + Constants.NOTE_WIDTH * .5;
			left0Y = _v0.y + sample1.y + Constants.NOTE_WIDTH * .5;
			left0Z = _v0.z + sample1.z;

			right0X = _v1.x + sample1.x + Constants.NOTE_WIDTH * .5;
			right0Y = _v1.y + sample1.y + Constants.NOTE_WIDTH * .5;
			right0Z = _v1.z + sample1.z;

			final nextSample = modSamples[i + 1];

			// calc normal
			var ndx = nextSample.x - sample1.x;
			var ndy = nextSample.y - sample1.y;
			var nInvLen = 1. / Math.sqrt(ndx * ndx + ndy * ndy);

			ndx *= nInvLen * halfWidth * nextSample.sx;
			ndy *= nInvLen * halfWidth * nextSample.sx;

			var nlx = -ndy;
			var nly = ndx;
			var nrx = ndy;
			var nry = -ndx;

			// twirl
			_m.identity();
			_m.rotate(0, hxd.Math.degToRad(nextSample.ry), 0);

			transformVec(nlx, nly, 0, _v0);
			transformVec(nrx, nry, 0, _v1);

			left1X = _v0.x + nextSample.x + Constants.NOTE_WIDTH * .5;
			left1Y = _v0.y + nextSample.y + Constants.NOTE_WIDTH * .5;
			left1Z = _v0.z + nextSample.z;

			right1X = _v1.x + nextSample.x + Constants.NOTE_WIDTH * .5;
			right1Y = _v1.y + nextSample.y + Constants.NOTE_WIDTH * .5;
			right1Z = _v1.z + nextSample.z;

			var tv = hxd.Math.lerp(frame.v, frame.v2, (i - 1) / totalSegs);
			var bv = hxd.Math.lerp(frame.v, frame.v2, i / totalSegs);

			if (i == totalSegs) {
				frame = strumLine.noteSkin.holdEnd[note.lane];
				tv = frame.v;
				bv = frame.v2;
			}

			var t0 = grain * (i - 1);
			var t1 = grain * i;

			if (t1 <= clip) {
				i++;
				continue;
			}

			if (t0 < clip) {
				final factor = (clip - t0) / (t1 - t0);

				left0X = hxd.Math.lerp(left0X, left1X, factor);
				left0Y = hxd.Math.lerp(left0Y, left1Y, factor);
				left0Z = hxd.Math.lerp(left0Z, left1Z, factor);

				right0X = hxd.Math.lerp(right0X, right1X, factor);
				right0Y = hxd.Math.lerp(right0Y, right1Y, factor);
				right0Z = hxd.Math.lerp(right0Z, right1Z, factor);

				tv = hxd.Math.lerp(tv, bv, factor);
			}

			final c0 = modSamples[i - 1];
			final c1 = sample1;

			pushVert(left0X, left0Y, left0Z, frame.u, tv, c0.r, c0.g, c0.b, c0.a, c0.or, c0.og, c0.ob, c0.oa);
			pushVert(right0X, right0Y, right0Z, frame.u2, tv, c0.r, c0.g, c0.b, c0.a, c0.or, c0.og, c0.ob, c0.oa);
			pushVert(left1X, left1Y, left1Z, frame.u, bv, c1.r, c1.g, c1.b, c1.a, c1.or, c1.og, c1.ob, c1.oa);
			pushVert(right1X, right1Y, right1Z, frame.u2, bv, c1.r, c1.g, c1.b, c1.a, c1.or, c1.og, c1.ob, c1.oa);

			i++;
		}

		renderer.uploadVerts(verts);
	}

	// legacy (without modchart) hold rendering, maaybe this will still be used
	//		inline function drawHold(note:Note) {
	//			inline function drawHoldPiece(frame:Tile, oX, oY, height) {
	//				var halfWidth = frame.width * Constants.NOTE_SCALE * .5;
	//
	//				// top left
	//				vertexArray[0] = -halfWidth + oX;
	//				vertexArray[1] = oY;
	//				vertexArray[2] = 0;
	//				// top right
	//				vertexArray[3] = halfWidth + oX;
	//				vertexArray[4] = oY;
	//				vertexArray[5] = 0;
	//				// bottom left
	//				vertexArray[6] = -halfWidth + oX;
	//				vertexArray[7] = oY + height;
	//				vertexArray[8] = 0;
	//				// bottom right
	//				vertexArray[9] = halfWidth + oX;
	//				vertexArray[10] = oY + height;
	//				vertexArray[11] = 0;
	//
	//				renderer.uploadVertsBasic(vertexArray, colorVec, frame);
	//			}
	//
	//			var frame = strumLine.noteSkin.holdBody[note.lane];
	//			var halfWidth = Constants.NOTE_WIDTH * .5;
	//			var oX = halfWidth + Util.calcNoteXPos(note.lane, strumLine.data.spacing);
	//			var oY = halfWidth + Util.calcNoteYPos(note.time, strumLine.clock);
	//
	//			var baseHeight = Util.calcHoldHeight(note.length, strumLine.clock);
	//			var endHeight = Constants.HOLD_END_LENGTH;
	//			var startHeight = Math.max(0, baseHeight - endHeight);
	//
	//			var endSizeMs = Util.pixelsToScroll(endHeight);
	//			var clipBody = startHeight * Math.max(0, Math.min(1, note.holdProgress / (note.length - endSizeMs)));
	//			drawHoldPiece(frame, oX, oY + clipBody, startHeight - clipBody);
	//
	//			frame = strumLine.noteSkin.holdEnd[note.lane];
	//			var clipEnd = endHeight * Math.max(0, Math.min(1, (note.holdProgress - (note.length - endSizeMs)) / endSizeMs));
	//			drawHoldPiece(frame, oX, oY + startHeight + clipEnd, endHeight - clipEnd);
	//		}
}
