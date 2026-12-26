package h2sl;

import h2sl.Lexer.Token;

class H2slUtils {
	public static function transpileToGLSL(h2slCode: String) : String {
		var tokens: Array<Token> = Lexer.tokenize(h2slCode);
		debug(tokens);
		return "peepee"; // Critical infrastructure
	}

	public static inline function debug(tokens: Array<Token>) : Void {
		Sys.println("TOKENS:");
		for (t in tokens) {
			Sys.println("      | " + t);
		}
		Sys.println("LEXER ERRORS: ");
		for (e in Lexer.errors) {
			Sys.println("      | " + e);
		}
	}
}