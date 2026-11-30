package kernel.system.macros;

#if macro
import haxe.macro.Printer;
import haxe.macro.Context;
import haxe.macro.Expr;

class ReferenceMacro {
	public static function build() {
		var fields:Array<Field> = Context.getBuildFields();
		var accumulation:Array<Field> = [];

		for (field in fields) {
			for (meta in field.meta) {
				if (meta.name != ":reference")
					continue;

                var complexT = switch (field.kind) {
                    case FVar(t, _):
                        t;
                    case _: null;
                };

				field.kind = FProp("get", "set", switch (field.kind) {
					case FVar(t, e): t;
					case _: null;
				}, null);

				accumulation.push({
					name: 'get_${field.name}',
					kind: FFun({
						args: [],
						expr: macro {
							return $e{meta.params[0]};
						},
						ret: complexT
					}),
					access: [APrivate, AInline],
					pos: field.pos
				});
				accumulation.push({
					name: 'set_${field.name}',
					kind: FFun({
						args: [
                            {
                                name: "__",
                                type: complexT
                            }
                        ],
						expr: macro {
							return $e{meta.params[0]} = __;
						},
						ret: complexT
					}),
					access: [APrivate, AInline],
					pos: field.pos
				});
			}
		}

		fields = fields.concat(accumulation);

		return fields;
	}
}
#end