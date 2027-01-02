package ui.nodes;

class ItemTools {
	public static function getDisplay(type: ItemType): String {
		switch(type) {
			case INT: return "Int";
			case FLOAT: return "Float";
			case VEC(size): return "Vec" + size;
			case IVEC(size): return "IVec" + size;
			case UVEC(size): return "UVec" + size;
			case LABEL: return "Label";
			case BOOL: return "Bool";
		}
	}

	public static function getIcon(type: ItemType): String {
		return "assets/sprites/" + switch ( type ) { // Im so optimzied :3
			case INT: "icons/int.png";
			case FLOAT: "icons/float.png";
			case VEC(size): "icons/v" + size + ".png";
			case IVEC(size): "icons/iv" + size + ".png";
			case UVEC(size): "icons/uv" + size + ".png";
			case BOOL: "icons/bool.png";
			case _: "what16.png";
		}
	}
}