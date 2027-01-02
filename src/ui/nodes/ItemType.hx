package ui.nodes;

enum ItemType {
	// Fields
	INT;
	FLOAT;
	VEC(size: Int);
	IVEC(size: Int);
	UVEC(size: Int);
	
	LABEL; // Static text label, not a Field. I aint like the rest of yall

	BOOL; // Checkmark, not a Field. I aint like the rest of yall

	V_COMPONENT; // Used by the physical subfields of a vector in the ui. Vectors show up as a colour picker if they are marked as colours in the source code.
}

enum Component {
	X;
	Y;
	Z;
	W;
}
