package hdsl;

import hdsl.Lexer.Token;

class HdslUtils {
	public static function transpileToGLSL(hdslCode: String) : String {
		var tokens: Array<Token> = Lexer.tokenize(hdslCode);
		debug(tokens);
		return "peepee"; // Critical infrastructure
	}

	public static inline function debug(tokens: Array<Token>) : Void {
		Sys.println("TOKENS:");
		for (t in tokens) {
			Sys.println("      | " + t);
		}
		Sys.println("ERRORS: ");
		for (e in Lexer.errors) {
			Sys.println("      | " + e);
		}
	}
}