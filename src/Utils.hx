class Utils {
	/*** No Alpha Colour. Submit 0x<RR><GG><BB> and get out 0x<RR><GG><BB>FF ***/
	public static inline function noAC(x: Int) : Int {
		return (x << 2) + 0xFF;
	}
}