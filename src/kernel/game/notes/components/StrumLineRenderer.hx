package kernel.game.notes.components;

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
@:access(h2d.Tile)
class StrumLineRenderer extends Object {
	static final posVec:Vector = new Vector();
	static final scaleVec:Vector = new Vector();
	static final colorVec:Vector4 = new Vector4();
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

			while (nIndex < notes.length && notes[nIndex].time - clock.getCurrentTime() < 1.5) {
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
		posVec.set(modSample.x - Constants.NOTE_WIDTH * .5, modSample.y - Constants.NOTE_WIDTH * .5, modSample.z);
		scaleVec.set(Constants.NOTE_SCALE, Constants.NOTE_SCALE);
		colorVec.set(1, 1, 1, 1);

		if (tmr > 0) {
			posVec.x -= 26;
			posVec.y -= 26;
		}

		renderer.uploadQuad(posVec, scaleVec, colorVec, frame);
	}

	inline function drawNote(note:Note) {
		if (note.state == Done || note.state == Uncompleted)
			return;

		if (note.state == Missed)
			colorVec.set(0.7, 0.7, 0.7, 1);
		else
			colorVec.set(1, 1, 1, 1);

		if (note.length > 0) {
			drawHold(note);
		}

		if (note.state == Holding)
			return;

		final modSample = Modman.instance.mods.getTapSample(note);

		// then draw note
		final frame = strumLine.noteSkin.noteFrames[note.lane];
		// posVec.set(Util.calcNoteXPos(note.lane, strumLine.data.spacing), Util.calcNoteYPos(note, strumLine.clock));
		posVec.set(modSample.x - Constants.NOTE_WIDTH * .5, modSample.y - Constants.NOTE_WIDTH * .5, modSample.z);
		scaleVec.set(Constants.NOTE_SCALE, Constants.NOTE_SCALE);

		renderer.uploadQuad(posVec, scaleVec, colorVec, frame);
	}

	// this only should be called by drawNote soo we skiping checks
	inline function drawHold(note:Note) {
		final modSamples = Modman.instance.mods.getHoldSamples(note);

		var frame = strumLine.noteSkin.holdBody[note.lane];
		var halfWidth = frame.width * 0.7 * .5;

		var i = 1;

		var verts = [];
		var normals = [];

		inline function pushVert(x, y, z, u, v, r, g, b, a) {
			verts.push(x);
			verts.push(y);
			verts.push(z);
			verts.push(u);
			verts.push(v);
			verts.push(r);
			verts.push(g);
			verts.push(b);
			verts.push(a);
		}

		// compute normals
		while (i < modSamples.length) {
			var sample0 = modSamples[i - 1];
			var sample1 = modSamples[i];

			var v0 = new Vector(sample0.x, sample0.y, sample0.z);
			var v1 = new Vector(sample1.x, sample1.y, sample1.z);
			var norm = (v1 - v0).normalized();
			norm.scale(halfWidth);

			var left = new Vector(-norm.y, norm.x) + v1;
			var right = new Vector(norm.y, -norm.x) + v1;

			left.x += Constants.NOTE_WIDTH * .5;
			left.y += Constants.NOTE_WIDTH * .5;

			right.x += Constants.NOTE_WIDTH * .5;
			right.y += Constants.NOTE_WIDTH * .5;

			normals.push(left);
			normals.push(right);

			i++;
		}

		var nIdx = 0;
		var totalSegs = Math.floor(normals.length / 2) - 1;

		var grain = Gameplay.instance.audio.stepDuration / Constants.HOLD_MOD_GRAIN;
		var clip = note.state == Holding ? note.holdProgress : 0.;

		while (nIdx < totalSegs) {
			var left0 = normals[nIdx * 2 + 0];
			var right0 = normals[nIdx * 2 + 1];
			var left1 = normals[nIdx * 2 + 2];
			var right1 = normals[nIdx * 2 + 3];

			var tv = hxd.Math.lerp(frame.v, frame.v2, nIdx / totalSegs);
			var bv = hxd.Math.lerp(frame.v, frame.v2, (1 + nIdx) / totalSegs);

			if (nIdx == totalSegs - 1) {
				frame = strumLine.noteSkin.holdEnd[note.lane];
				tv = frame.v;
				bv = frame.v2;
			}

			var t0 = grain * nIdx;
			var t1 = grain * (nIdx + 1);

			if (t1 <= clip) {
				nIdx++;
				continue;
			}

			if (t0 < clip) {
				final factor = (clip - t0) / (t1 - t0);

				left0.x = hxd.Math.lerp(left0.x, left1.x, factor);
				left0.y = hxd.Math.lerp(left0.y, left1.y, factor);
				left0.z = hxd.Math.lerp(left0.z, left1.z, factor);

				right0.x = hxd.Math.lerp(right0.x, right1.x, factor);
				right0.y = hxd.Math.lerp(right0.y, right1.y, factor);
				right0.z = hxd.Math.lerp(right0.z, right1.z, factor);

				tv = hxd.Math.lerp(tv, bv, factor);
			}

			pushVert(left0.x, left0.y, left0.z, frame.u, tv, 1, 1, 1, 1);
			pushVert(right0.x, right0.y, right0.z, frame.u2, tv, 1, 1, 1, 1);
			pushVert(left1.x, left1.y, left1.z, frame.u, bv, 1, 1, 1, 1);
			pushVert(right1.x, right1.y, right1.z, frame.u2, bv, 1, 1, 1, 1);

			nIdx++;
		}

		renderer.uploadVerts(verts);
		// throw '';
	}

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
