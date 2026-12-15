package kernel.system.macros;

#if macro
import haxe.macro.Printer;
import haxe.macro.Context;
import haxe.macro.Expr;

class FuckYouHaxeMacro {
	public static function build() {
		var fields:Array<Field> = Context.getBuildFields();
		var accumulation:Array<Field> = [];

		for (field in fields) {
			for (meta in field.meta) {
				if (meta.name != ":fuckYouHaxe")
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

				final hasGet = fields.filter(f -> f.name == 'get_${field.name}').length > 0;
				final hasSet = fields.filter(f -> f.name == 'set_${field.name}').length > 0;

				if (!hasGet)
					accumulation.push({
						name: 'get_${field.name}',
						kind: FFun({
							args: [],
							expr: macro {
								return $i{field.name};
							},
							ret: complexT
						}),
						access: [APrivate, AInline],
						pos: field.pos
					});
				if (!hasSet)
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
								return $i{field.name} = __;
							},
							ret: complexT
						}),
						access: [APrivate, AInline],
						pos: field.pos
					});

				field.meta.push({
					name: ":isVar",
					pos: Context.currentPos()
				});
			}
		}

		fields = fields.concat(accumulation);

		return fields;
	}
}
#end
