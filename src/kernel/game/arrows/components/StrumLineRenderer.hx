package kernel.game.arrows.components;

import h3d.scene.Object;
import h3d.scene.Mesh;
import kernel.system.graphics.KBatcher;
import h3d.Vector;
import h3d.Vector4;
import h2d.Tile;
import h3d.scene.RenderContext;
import kernel.impl.KSparrow;

// this class manages rendering and some of animatioon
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
		var tmr = strumLine.bStrum[strum.lane].animTmr;

		final skin = strumLine.noteSkin;
		final seq = tmr == 0 ? skin.strumStatic[strum.lane] : (tmr > 0 ? skin.strumConfirm[strum.lane] : skin.strumPressed[strum.lane]);
		var frame = seq[Std.int((1 - Math.abs(tmr)) * (seq.length - 1))];

		posVec.set(strum.lane * (Constants.NOTE_WIDTH * strumLine.data.spacing), 75);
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

		// then draw note
		final frame = strumLine.noteSkin.noteFrames[note.lane];
		posVec.set(note.lane * (Constants.NOTE_WIDTH * strumLine.data.spacing), 75 + Util.calcNoteYPos(note, strumLine.clock));
		scaleVec.set(Constants.NOTE_SCALE, Constants.NOTE_SCALE);

		renderer.uploadQuad(posVec, scaleVec, colorVec, frame);
	}

	// this only should be called by drawNote soo we skiping checks
	inline function drawHold(note:Note) {
		inline function drawHoldPiece(frame:Tile, oX, oY, height) {
			var halfWidth = frame.width * Constants.NOTE_SCALE * .5;

			// top left
			vertexArray[0] = -halfWidth + oX;
			vertexArray[1] = oY;
			vertexArray[2] = 0;
			// top right
			vertexArray[3] = halfWidth + oX;
			vertexArray[4] = oY;
			vertexArray[5] = 0;
			// bottom left
			vertexArray[6] = -halfWidth + oX;
			vertexArray[7] = oY + height;
			vertexArray[8] = 0;
			// bottom right
			vertexArray[9] = halfWidth + oX;
			vertexArray[10] = oY + height;
			vertexArray[11] = 0;

			renderer.uploadVerts(vertexArray, colorVec, frame);
		}

		var frame = strumLine.noteSkin.holdBody[note.lane];
		var halfWidth = Constants.NOTE_WIDTH * .5;
		var oX = halfWidth + note.lane * (Constants.NOTE_WIDTH * strumLine.data.spacing);
		var oY = halfWidth + 75 + Util.calcNoteYPos(note, strumLine.clock);

		var baseHeight = Util.calcHoldHeight(note, strumLine.clock);
		var endHeight = Constants.HOLD_END_LENGTH;
		var startHeight = Math.max(0, baseHeight - endHeight);

		var endSizeMs = Util.pixelsToScroll(endHeight);
		var clipBody = startHeight * Math.max(0, Math.min(1, note.holdProgress / (note.length - endSizeMs)));
		drawHoldPiece(frame, oX, oY + clipBody, startHeight - clipBody);

		frame = strumLine.noteSkin.holdEnd[note.lane];
		var clipEnd = endHeight * Math.max(0, Math.min(1, (note.holdProgress - (note.length - endSizeMs)) / endSizeMs));
		drawHoldPiece(frame, oX, oY + startHeight + clipEnd, endHeight - clipEnd);
	}
}
