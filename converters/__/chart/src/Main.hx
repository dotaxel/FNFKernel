package;

// TODO: maybe its a better option to make a moonchart format for kernel
// cuz its super annoying to make each format convertion ngl
// but id have to study moonchart for that so rn im just using this
// mooonchart is straight shit bruh
import moonchart.formats.StepMania;
// import moonchart.formats.fnf.legacy.FNFLegacy.FNFLegacyEvent;
import moonchart.formats.fnf.legacy.FNFLegacy.FNFLegacyBasic;
import moonchart.formats.fnf.FNFVSlice;
import sys.FileSystem;
import moonchart.formats.fnf.FNFCodename;
import haxe.Json;
import sys.io.File;
import moonchart.formats.fnf.legacy.FNFPsych;
import moonchart.formats.fnf.legacy.FNFPsych.PsychSection;

enum abstract ChartInput(Int) from Int to Int {
	public var PSYCH:ChartInput = 0;
	public var CODENAME:ChartInput = 1;
	public var VSLICE:ChartInput = 2;
	public var STEPMANIA:ChartInput = 3;

	public function toString() {
		return switch (this) {
			case PSYCH: "psych";
			case CODENAME: "codename";
			case VSLICE: "vslice";
			case STEPMANIA: "stepmania";
			case _: return "alaverga we";
		}
	}
}

class Main {
	static function main() {
		var input:ChartInput = null;

		while (true) {
			Sys.print("escribe el tipo de chart de input (0 = psych, 1 = codename, 2 = vslice, 3 = stepmania): ");
			var sdinInp = Std.parseInt(Sys.stdin().readLine());

			if (!Math.isNaN(sdinInp)) {
				input = sdinInp;
				break;
			} else {
				Sys.println("che pone algo bien boludo messi");
			}
		}

		var chart:KChartData = null;

		switch (input) {
			case PSYCH:
				var strumLines:Array<KStrumLine> = [];

				var events = FileSystem.exists('events.json') ? File.getContent('events.json') : null;
				var psychFmt = new FNFPsych().fromJson(File.getContent('input.json'), events);

				for (i => plr in [psychFmt.data.song.player2, psychFmt.data.song.player1, psychFmt.data.song.gfVersion]) {
					strumLines.push({
						role: i == 0 ? OPPONENT : (i == 1 ? PLAYER : EXTRA),
						singers: [plr],
						visible: i != 2,
						// girlfriend ni se va a ver alaverga
						pivot: 0.25 + (0.5) * i,
						spacing: 1,
						notes: []
					});
				}

				var fmt:Null<String> = Reflect.field(psychFmt.data.song, "format");
				var v1 = fmt != null && StringTools.startsWith(fmt, "psych_v1");

				for (section in psychFmt.data.song.notes) {
					if (section.sectionNotes == null)
						continue;

					var mustHit = section.mustHitSection == true;
					var gfSection = (cast section : PsychSection).gfSection == true;

					for (note in section.sectionNotes) {
						var rawLane:Int = Std.int(note.lane);
						if (rawLane < 0 || rawLane > 7)
							continue;

						if (!v1 && !mustHit)
							rawLane = (rawLane + 4) % 8;

						var isPlayer = rawLane < 4;

						var plr = (gfSection && isPlayer == mustHit) ? 2 : (isPlayer ? 1 : 0);

						var len:Float = note[2];
						if (Math.isNaN(len))
							len = 0;

						strumLines[plr].notes.push({
							time: note.time * 0.001,
							length: len * 0.001,
							lane: rawLane % 4
						});
					}
				}

				// detectar eventos de mierda
				//				var fmtEvents = psychFmt.getEvents();
				//				var events = [];
				//
				//				for (ev in fmtEvents) {
				//					switch (ev.name) {
				//						case FNFLegacyEvent.MUST_HIT_SECTION:
				//							event.push({
				//								event: "FocusCamera",
				//								step: ev.time
				//							});
				//					}
				//				}

				chart = {
					characters: [
						psychFmt.data.song.player2,
						psychFmt.data.song.player1,
						psychFmt.data.song.gfVersion
					],
					strumlines: strumLines,
					stage: psychFmt.data.song.stage,
					displayName: psychFmt.data.song.song,
					bpm: psychFmt.data.song.bpm,
					speed: psychFmt.data.song.speed,
					events: [],
					vocals: psychFmt.data.song.needsVoices ? SINGLE : NONE
				};

			case CODENAME:
				var strumLines:Array<KStrumLine> = [];

				var codenameFmt = new FNFCodename().fromJson(File.getContent('input.json'), File.getContent('meta.json'));

				var allChars = [];
				for (i => strumine in codenameFmt.data.strumLines) {
					allChars = allChars.concat(strumine.characters);

					strumLines.push({
						role: strumine.type == 0 ? OPPONENT : (strumine.type == 1 ? PLAYER : EXTRA),
						singers: strumine.characters,
						visible: strumine.visible,
						pivot: strumine.strumLinePos != null ? strumine.strumLinePos : (strumine.type == 1 ? 0.75 : 0.25),
						spacing: 1,
						notes: [
							for (note in strumine.notes)
								{
									time: note.time * 0.001,
									lane: note.id,
									length: note.sLen * 0.001
								}
						]
					});
				}

				chart = {
					characters: allChars,
					strumlines: strumLines,
					stage: codenameFmt.data.stage ?? "milka",
					displayName: codenameFmt.meta.displayName,
					bpm: codenameFmt.meta.bpm,
					speed: codenameFmt.data.scrollSpeed,
					events: [],
					vocals: codenameFmt.meta.needsVoices ? SINGLE : NONE
				};

			case VSLICE:
				var vslice = new FNFVSlice().fromJson(File.getContent('input.json'), File.getContent('meta.json'));
				var strumLines:Array<KStrumLine> = [];

				trace(vslice);

				var characters = [
					vslice.meta.playData.characters.opponent,
					vslice.meta.playData.characters.player,
					vslice.meta.playData.characters.girlfriend
				];
				for (i => plr in characters) {
					strumLines.push({
						role: i == 0 ? OPPONENT : (i == 1 ? PLAYER : EXTRA),
						singers: [plr],
						visible: i != 2,
						// girlfriend ni se va a ver alaverga
						pivot: 0.25 + (0.5) * i,
						spacing: 1,
						notes: []
					});
				}

				var notes = vslice.getNotes('hard');

				for (note in notes) {
					var pyr = Math.floor(note.lane / 4);
					var lane = note.lane % 4;

					strumLines[pyr].notes.push({
						time: note.time * 0.001,
						lane: lane,
						length: note.length * 0.001
					});
				}

				var evs:Array<KChartEvent> = [];

				for (ev in vslice.getEvents()) {
					switch (ev.name) {
						case "FocusCamera":
							final charId = ev.data?.char ?? -1;

							final char:String = switch (charId) {
								// bf
								case 0: characters[1];
								// dad
								case 1: characters[0];
								// gf
								case 2: characters[2];
								case _: "";
							}
							final x:Float = ev.data?.x ?? 0;
							final y:Float = ev.data?.y ?? 0;
							var kind;
							final ease = ev.data?.ease ?? "";
							final easeDir = ev.data?.easeDir ?? "";
							final dur:Float = ev.data?.duration ?? 0;

							switch (ease)
							{
							      case "CLASSIC" | "":
									kind = "funkin";
								case "INSTANT":
								      kind = "instant";
								case _:
								      kind = "tween";
							}

							evs.push({
								event: "FocusCamera",
								time: ev.time * 0.001,
								params: [char, x, y, kind, ease + easeDir, dur]
							});

							trace(ev.data, evs[evs.length - 1]);
					}
				}

				chart = {
					characters: characters,
					strumlines: strumLines,
					stage: vslice.meta.playData.stage,
					displayName: vslice.meta.songName,
					bpm: vslice.meta.timeChanges[0].bpm,
					speed: vslice.data.scrollSpeed.get('hard'),
					events: evs,
					vocals: SPLIT_BY_SINGER
				};
			case STEPMANIA:
				var sm = new StepMania().fromStepMania(File.getContent('input.sm'));

				var strumLines:Array<KStrumLine> = [];

				for (i => plr in ["dad", "boyfriend"]) {
					strumLines.push({
						role: i == 0 ? OPPONENT : (i == 1 ? PLAYER : EXTRA),
						singers: [plr],
						visible: i != 2,
						// girlfriend ni se va a ver alaverga
						pivot: 0.25 + (0.5) * i,
						spacing: 1,
						notes: []
					});
				}

				var notes = sm.getNotes();

				for (note in notes) {
					var pyr = Math.floor(note.lane / 4);
					var lane = note.lane % 4;

					strumLines[pyr].notes.push({
						time: note.time * 0.001,
						lane: lane,
						length: note.length * 0.001
					});
				}

				chart = {
					characters: ["dad", "opponent"],
					strumlines: strumLines,
					stage: "milka",
					displayName: sm.data.TITLE,
					bpm: sm.data.BPMS[0].bpm,
					speed: 1,
					events: [],
					vocals: NONE
				};
		}

		File.saveContent(Sys.getCwd() + '/chart.json', Json.stringify(chart));
	}
}

typedef KChartData = {
	displayName:String,
	bpm:Float,
	speed:Float,
	vocals:KVocals,
	stage:String,

	characters:Array<String>,
	strumlines:Array<KStrumLine>,
	events:Array<KChartEvent>
}

enum abstract KVocals(String) to String {
	public var NONE:KVocals = "none";
	public var SINGLE:KVocals = "single";
	public var SPLIT_BY_ROLE:KVocals = "split_by_role";
	public var SPLIT_BY_SINGER:KVocals = "split_by_singer";
}

enum abstract KStrumLineRole(String) to String {
	public var OPPONENT:KStrumLineRole = "opponent";
	public var PLAYER:KStrumLineRole = "player";
	public var DJ:KStrumLineRole = "dj";
	public var EXTRA:KStrumLineRole = "extra";
}

typedef KChartEvent = {
	event:String,
	time:Float,
	params:Array<Dynamic>
}

typedef KStrumLine = {
	singers:Array<String>,
	role:KStrumLineRole,
	visible:Bool,
	pivot:Float,
	spacing:Float,
	notes:Array<KNote>
}

typedef KNote = {
	time:Float,
	length:Float,
	lane:Int
}
