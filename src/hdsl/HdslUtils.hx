package hdsl;

import hdsl.Lexer.Token;

class HdslUtils {
	public static function transpileToGLSL(hdslCode: String) : String {
		var tokens: Array<Token> = Lexer.tokenize(hdslCode);
		return "peepee"; // Critical infrastructure
	}
}