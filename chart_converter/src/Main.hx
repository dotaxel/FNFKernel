package;

// mooonchart is straight shit bruh

import moonchart.formats.fnf.legacy.FNFLegacy.FNFLegacyEvent;
import moonchart.formats.fnf.legacy.FNFLegacy.FNFLegacyBasic;
import moonchart.formats.fnf.FNFVSlice;
import sys.FileSystem;
import moonchart.formats.fnf.FNFCodename;
import haxe.Json;
import sys.io.File;
import moonchart.formats.fnf.legacy.FNFPsych;
import moonchart.formats.fnf.legacy.FNFPsych.PsychSection;

enum abstract ChartInput(Int) from Int to Int
{
    public var PSYCH:ChartInput = 0;
    public var CODENAME:ChartInput = 1;
    public var VSLICE:ChartInput = 2;

    public function toString()
    {
        return switch (this)
        {
            case PSYCH: "psych";
            case CODENAME: "codename";
            case VSLICE: "vslice";
            case _: return "alaverga we";
        }
    }
}

class Main
{
    static function main() {
        var input:ChartInput = null;

        while (true)
        {
            Sys.print("escribe el tipo de chart de input (0 = psych, 1 = codename, 2 = vslice): ");
            var sdinInp = Std.parseInt(Sys.stdin().readLine());

            if (!Math.isNaN(sdinInp))
            {
                input = sdinInp;
                break;
            } else {
                Sys.println("che pone algo bien boludo messi");
            }
        }

        var chart:ChartFmt = null;

        switch (input)
        {
            case PSYCH:
                var strumLines:Array<KStrumLine> = [];

                var events = FileSystem.exists('events.json') ? File.getContent('events.json') : null;
                var psychFmt = new FNFPsych().fromJson(File.getContent('input.json'), events);

                for (i => plr in [psychFmt.data.song.player2, psychFmt.data.song.player1, psychFmt.data.song.gfVersion])
                {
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

                for (section in psychFmt.data.song.notes)
                {
                    if (section.sectionNotes == null) continue;

                    var mustHit = section.mustHitSection == true;
                    var gfSection = (cast section:PsychSection).gfSection == true;

                    for (note in section.sectionNotes)
                    {
                        var rawLane:Int = Std.int(note.lane);
                        if (rawLane < 0 || rawLane > 7) continue;

                        if (!v1 && !mustHit) rawLane = (rawLane + 4) % 8;

                        var isPlayer = rawLane < 4;

                        var plr = (gfSection && isPlayer == mustHit) ? 2 : (isPlayer ? 1 : 0);

                        var len:Float = note[2];
                        if (Math.isNaN(len)) len = 0;

                        strumLines[plr].notes.push({
                            time: note.time * 0.001,
                            length: len * 0.001,
                            lane: rawLane % 4
                        });
                    }
                }

                // detectar eventos de mierda
                // var fmtEvents = psychFmt.getEvents();
                // var events = [];

                // for (ev in fmtEvents)
                // {
                //     switch (ev.name)
                //     {
                //         case FNFLegacyEvent.MUST_HIT_SECTION:
                //             event.push({
                //                 event: "FocusCamera",
                //                 step: ev.time
                //             });
                //     }
                // }

                chart = {
                    characters: [psychFmt.data.song.player2, psychFmt.data.song.player1, psychFmt.data.song.gfVersion],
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
                for (i => strumine in codenameFmt.data.strumLines)
                {
                    allChars = allChars.concat(strumine.characters);

                    strumLines.push({
                        role: strumine.type == 0 ? OPPONENT : (strumine.type == 1 ? PLAYER : EXTRA),
                        singers: strumine.characters,
                        visible: strumine.visible,
                        pivot: strumine.strumLinePos != null ? strumine.strumLinePos : (strumine.type == 1 ? 0.75 : 0.25),
                        spacing: 1,
                        notes: [for (note in strumine.notes) {
                            time: note.time * 0.001,
                            lane: note.id,
                            length: note.sLen * 0.001
                        }]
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
                // var psychFmt = new FNFPsych().fromJson(File.getContent('input.json'), events);

        }

        File.saveContent(Sys.getCwd() + '/chart.json', Json.stringify(chart));
    }
}

typedef ChartFmt = {
    displayName:String,
    bpm:Float,
    speed:Float,
    vocals:KVocals,
    stage:String,

    characters:Array<String>,
    strumlines: Array<KStrumLine>,
    events:Array<KChartEvent>
}

enum abstract KVocals(String) to String
{
    public var NONE:KVocals = "none";
    public var SINGLE:KVocals = "single";
    public var SPLIT_BY_ROLE:KVocals = "split_by_role";
    public var SPLIT_BY_SINGER:KVocals = "split_by_singer";
}

enum abstract KStrumLineRole(String) to String
{
    public var OPPONENT:KStrumLineRole = "opponent";    
    public var PLAYER:KStrumLineRole = "player";    
    public var EXTRA:KStrumLineRole = "extra";    
}

typedef KChartEvent = {
    event: String,
    step: Float,
    params: Array<Dynamic>
}
typedef KStrumLine = {
    singers:Array<String>,
    role: KStrumLineRole,
    visible:Bool,
    pivot:Float,
    spacing:Float,
    notes: Array<KNote>
}

typedef KNote = {
    time:Float,
    length:Float,
    lane:Int
}