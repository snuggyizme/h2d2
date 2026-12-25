package hdsl;

import hdsl.Lexer.TokenType.*;

enum TokenType {
	SEMICOLON;
	PAREN_OPEN;
	PAREN_CLOSE;
	BRACE_OPEN;
	BRACE_CLOSE;
	DOLLAR;

	IDENTIFIER(name: String);
	
	LITERAL_FLOAT(value: Float);
	LITERAL_INT(value: Int);
	LITERAL_BOOL(value: Bool);

	TYPE_VOID;
	TYPE_FLOAT;
	TYPE_INT;
	TYPE_BOOL;
	TYPE_VEC2;
	TYPE_VEC3;
	TYPE_VEC4;
	TYPE_IVEC2;
	TYPE_IVEC3;
	TYPE_IVEC4;
	TYPE_UVEC2;
	TYPE_UVEC3;
	TYPE_UVEC4;

	DEC_CONST;
	DEC_UNIFORM;
	DEC_BUFFER;

	STAGE_INIT;
	STAGE_REPEAT;
	STAGE_FRAGMENT;

	IF;
	ELSE;
	WHILE;
	BREAK;
	CONTINUE;
	RETURN;
	PASS;

	INCLUDE(path: String);

	OP_ADD; // + ( Also pos unary )
	OP_SUB; // - ( Also neg unary ) 
	OP_MUL; // *
	OP_DIV; // /
	OP_FLOOR_DIV; // // // Woah that looks funky
	OP_MOD; // %
	OP_ASSIGN; // =
	OP_ADD_ASSIGN; // +=
	OP_SUB_ASSIGN; // -=
	OP_MUL_ASSIGN; // *=
	OP_DIV_ASSIGN; // /=
	OP_FLOOR_DIV_ASSIGN; // //=
	OP_MOD_ASSIGN; // %=
	OP_EQ; // ==
	OP_NEQ; // !=
	OP_LT; // <
	OP_GT; // >
	OP_LTE; // <=
	OP_GTE; // >=
	OP_INC; // ++
	OP_DEC; // --
	OP_AND; // &&
	OP_OR; // ||
	OP_NOT; // !
}

class Lexer {
	private static var source: String;

	private static var tokens: Array<Token>;

	public static var errors: Array<LexerError>; // Fetch them yourself

	private static var i: Int;
	private static var line: Int = 1;
	private static var col: Int = 1;

	public static function tokenize(x: String) : Array<Token> {
		reset(x);

		while ( inFile() ) { scanToken(); }

		return tokens;
	}

	private static function reset(x: String) : Void {
		source = x;
		tokens = [];
		errors = [];
		i = 0;
		line = 1;
		col = 1;
	}

	private static function scanToken() : Void {
		var char: String = next();

		switch ( char ) {
			// WHITESPACE

			case " " | "\t" | "\r":
				// Ignore whitespace
			case "\n":
				line++;
				col = 1;
			case ";":
				skipComment();
			
			
			// SYMBOLS
			
			case "(":
				add(PAREN_OPEN, char);
			
			case ")":
				add(PAREN_CLOSE, char);
			
			case "{":
				add(BRACE_OPEN, char);
			
			case "}":
				add(BRACE_CLOSE, char);
			
			
			// MONEY MONEY MONEY
			
			case "$":
				add(DOLLAR, char);
			
			
			// OPERATORS (oh boy...)
			
			case "+":
				if ( inFile(1) && get(1) == "=" ) {
					add(OP_ADD_ASSIGN, "+=");
					next();
				} else
				if ( inFile(1) && get(1) == "+" ) {
					add(OP_INC, "++");
					next();
				} else
				{
					add(OP_ADD, char);
				}
			
			case "-":
				if ( inFile(1) && get(1) == "=" ) {
					add(OP_SUB_ASSIGN, "-=");
				} else
				if ( inFile(1) && get(1) == "-" ) {
					add(OP_DEC, "--");
				} else
				{
					add(OP_SUB, "-");
				}
			
			case "*":
				if ( inFile(1) && get(1) == "=" ) {
					add(OP_MUL_ASSIGN, "*=");
				} else
				{ // Thank god it gets shorter here guh im sweating (foreshadowing)
					add(OP_MUL, char);
				}
			
			case "/":
				if ( inFile(1) && get(1) == "=" ) {
					add(OP_DIV_ASSIGN, "/=");
				} else
				if ( inFile(1) && get(1) == "/" ) {
					var ass: Bool = ( get(2) == "=" && inFile(2) );
					add(( ass ) ? OP_FLOOR_DIV_ASSIGN : OP_FLOOR_DIV, ( ass ) ? "//=" : "//");
				} else
				{
					add(OP_DIV, char);
				}
			
			
			// Now the other stuff, yippee

			case _:
				if ( isDigit(char) ) {
					scanNumber();
				} else
				if ( isAlpha(char) ) {
					// scanIdentifier();
				} else
				{

				}
		}
	}

	private static inline function next() : String {
		i++;
		col++;
		return get();
	}

	private static inline function inFile(offset: Int = 0) : Bool {
		return !((i + offset) >= source.length);
	}

	private static inline function skipComment() : Void {
		while ( inFile() && next() != "\n" ) { next(); }
	}

	private static inline function get(offset: Int = 0, size: Int = 1) : String {
		var a: Int = i + offset;
		var b: Int = a + size;
		return [for (x in a...b) source.charAt(x)].join("");
	}

	private static inline function isDigit(x: String) : Bool {
		return ( x >= "0" ) && ( x <= "9" );
	}

	private static inline function isAlpha(x: String) : Bool {
		return ( ( x >= "a" ) && ( x <= "z") ) || ( ( x >= "A" ) && ( x <= "Z" ) ) || ( "char" == "_" );
	}

	private static inline function add(type: TokenType, lexeme: String, y: Int = -1, x: Int = -1) : Void {
		y = ( y == -1 ) ? line : y;
		x = ( x == -1 ) ? col  : x;

		tokens.push(new Token(type, lexeme, y, x));
	}

	private static function scanNumber() {
		while ( inFile() && isDigit(get()) ) {
			next();
		}
	}

	private static function err(x: String) /* This is evil add() */ : Void {
		errors.push(new LexerError(x, line, col));
	}
}

class Token {
	var type: TokenType;
	var lexeme: String;
	var line: Int;
	var col: Int;

	public function new(a: TokenType, b: String, c: Int, d: Int) : Void {
		this.type = a;
		this.lexeme = b;
		this.line = c;
		this.col = d;
	}
}

class LexerError {
	public var message: String;
	public var line: Int;
	public var column: Int;

	public function new(a: String, b: Int, c: Int) : Void {
		this.message = a;
		this.line = b;
		this.column = c;
	}
}