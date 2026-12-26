package hdsl;

import hdsl.Lexer.TokenType.*;

class Parser {
	private static var tokens: Array<Token>;
	private static var i: Int;

	public static var errors: Array<ParserError>;

	public static function parse(input: Array<Token>) : SyntaxTree {
		while ( get() != EOF ) {
			
		}
	}

	private static inline function get(offset: Int) : Token {
		return tokens[i + offset];
	}

	private static inline function next(steps: Int = 1) : Token {
		var firstConsumedToken: Token = tokens[i];
		i += steps;
		return firstConsumedToken;
	}
}

class ParserError {
	public var message: String;
	public var line: Int;
	public var col: Int;
	public var token: Token;

	public function new(a: String, b: Int, c: Int, d: Token) : Void {
		this.message = a;
		this.line = b;
		this.col = c;
		this.token = d;
	}

	public function toString() : String {
		return '! Error at $line:$col ( Near "${token.lexeme}" ) ! : $message';
	}
}