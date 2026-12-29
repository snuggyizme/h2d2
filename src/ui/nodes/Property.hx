package ui.nodes;

enum Property {
	INT;
	FLOAT;
	VEC(size: Int);
	IVEC(size: Int);
	UVEC(size: Int);
	
	BOOL; // Checkmark, not a Field. I aint like the rest of yall
}