package ui.nodes;

import haxe.ui.components.TextField;

class Field extends TextField {
	public var type: ItemType;

	public function new(type: ItemType) {
		super();

		this.type = type;

		placeholder = '${ItemTools.getDisplay(type)}...';
		icon = ItemTools.getIcon(type);
		restrictChars = switch ( type ) {
			case INT: "0123456789-";
			case FLOAT | VEC(_) | IVEC(_) | UVEC(_): "0123456789.-";
			case _: "pee";
		}
	}
}