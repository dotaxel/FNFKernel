package kernel.game.notes.mod;

import kernel.game.notes.Note;
import kernel.game.notes.Strum;

// TODO: maybe move properties here? (accessors of time, length, lane, player etc)
abstract MProp(Dynamic) {
    private inline function new(value:Dynamic) {
        this = value;
    }

    @:from
    static inline function fromStrum(prop:Strum):MProp {
        return new MProp(prop);
    }
    @:from
    static inline function fromNote(prop:Note):MProp {
        return new MProp(prop);
    }

    public inline function isStrum():Bool return Std.isOfType(this, Strum);
    public inline function isNote():Bool return Std.isOfType(this, Note);
    
    public inline function asStrum():Strum return (this : Strum);
    public inline function asNote():Note return (this : Note);
}
