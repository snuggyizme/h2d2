package h2sl;

enum TokenType {
	EOF;
	SEMICOLON;
	PAREN_OPEN;
	PAREN_CLOSE;
	BRACE_OPEN;
	BRACE_CLOSE;
	DOLLAR;
	COMMA;
	DOT;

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

	IF;
	ELSE;
	WHILE;
	BREAK;
	CONTINUE;
	RETURN;
	PASS;
	// REPEAT; // The whole point lmao // Replaced by DEFINE PASS OVER
	FRAMELOOP_DEFINE;
	// Frameloop pass
	FRAMELOOP_OVER;
	// Why didn't I have any of these before lol:
	FOR;
	FUNC;
	// Oh good idea me, have pub/priv for #includes!
	PUBLIC;
	PRIVATE; // parts :3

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
	private static var line: Int;
	private static var col: Int;

	private static var tokenStartReadLine: Int;
	private static var tokenStartReadCol: Int;

	public static function tokenize(x: String) : Array<Token> {
		reset(x);

		while ( inFile() ) { scanToken(); }

		add(EOF, "");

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
		tokenStartReadLine = line;
		tokenStartReadCol = col;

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
			
			
			// This isnt as fun... no money... <unhappy crab noises>

			case ",":
				add(COMMA, char);
			
			case ".":
				if ( isTrueDigit(get(1)) ) { add(DOT, char); } else { scanNumber(); }
			
			// OPERATORS (oh boy...)
			
			case "+":
				if ( inFile() && get() == "=" ) {
					add(OP_ADD_ASSIGN, "+=");
					next();
				} else
				if ( inFile() && get() == "+" ) {
					add(OP_INC, "++");
					next();
				} else
				{
					add(OP_ADD, char);
				}
			
			case "-":
				if ( inFile() && get() == "=" ) {
					add(OP_SUB_ASSIGN, "-=");
					next();
				} else
				if ( inFile() && get() == "-" ) {
					add(OP_DEC, "--");
					next();
				} else
				{
					add(OP_SUB, "-");
				}
			
			case "*":
				if ( inFile() && get() == "=" ) {
					add(OP_MUL_ASSIGN, "*=");
					next();
				} else
				{ // Thank god it gets shorter here guh im sweating (foreshadowing)
					add(OP_MUL, char);
				}
			
			case "/":
				if ( inFile() && get() == "=" ) {
					add(OP_DIV_ASSIGN, "/=");
					next();
				} else
				if ( inFile() && get() == "/" ) {
					var ass: Bool = ( inFile(1) && get(1) == "=" );
					add(( ass ) ? OP_FLOOR_DIV_ASSIGN : OP_FLOOR_DIV, ( ass ) ? "//=" : "//");
					next(( ass ) ? 2 : 1);
				} else
				{
					add(OP_DIV, char);
				}
			
			case "%":
				if ( inFile() && get() == "=" ) {
					add(OP_MOD_ASSIGN, "%=");
					next();
				} else
				{
					add(OP_MOD, char);
				}
			
			case "=":
				if ( inFile() && get() == "=" ) {
					add(OP_EQ, "==");
					next();
				} else
				{
					add(OP_ASSIGN, char);
				}
			
			case "!":
				if ( inFile() && get() == "=" ) {
					add(OP_NEQ, "!=");
					next();
				} else
				{
					add(OP_NOT, char);
				}
			
			case ">":
				if ( inFile() && get() == "=" ) {
					add(OP_GTE, ">=");
					next();
				} else
				{
					add(OP_GT, char);
				}
			
			case "<":
				if ( inFile() && get() == "=" ) {
					add(OP_LTE, "<=");
					next();
				} else
				{
					add(OP_LT, char);
				}
			
			case "&": /* wow!! ↓↓ reference */
				if ( inFile() && get() == "&" ) {
					add(OP_AND, "&&");
					next();
				} else
				{
					err("AND operator is formed '&&'");
				}
			
			case "|":
				if ( inFile() && get() == "|" ) {
					add(OP_OR, "||");
					next();
				} else
				{
					err("OR operator is formed '||'");
				}
			
			
			// Now the other stuff, yippee

			case _:
				if ( ( isTrueDigit(char) ) || ( char == "." && inFile() && isTrueDigit(get()) ) ) {
					scanNumber();
				} else
				if ( isAlpha(char) ) {
					scanIdentifier();
				} else
				{
					err("Unexpected character");
				}
		}
	}

	private static inline function next(amount: Int = 1) : String {
		var guh: String = get();
		i += amount;
		col += amount;
		return guh;
	}

	private static inline function inFile(offset: Int = 0) : Bool {
		return !((i + offset) >= source.length);
	}

	private static inline function skipComment() : Void {
		while ( inFile() && get() != "\n" ) { next(); }
	}

	private static inline function get(offset: Int = 0, size: Int = 1) : String {
		var a: Int = i + offset;
		var b: Int = a + size;
		return [for (x in a...b) source.charAt(x)].join("");
	}

	private static inline function isTrueDigit(x: String) : Bool {
		return ( ( x >= "0" ) && ( x <= "9" ) );
	}

	private static inline function isDigit(x: String) : Bool {
		return isTrueDigit(x) /* || ( x == "." ) Begone :3 */ || ( x == "_" ); // Allow _ for spacing (e.g. 1_000_000)
	}

	private static inline function isAlpha(x: String) : Bool {
		return ( ( x >= "a" ) && ( x <= "z") ) || ( ( x >= "A" ) && ( x <= "Z" ) ) || ( x == "_" );
	}

	private static inline function isAlphaNumeric(x: String) : Bool {
		return isDigit(x) || isAlpha(x);
	}

	private static inline function add(type: TokenType, lexeme: String, y: Int = -1, x: Int = -1) : Void {
		y = ( y == -1 ) ? tokenStartReadLine : y;
		x = ( x == -1 ) ? tokenStartReadCol  : x;

		tokens.push(new Token(type, lexeme, y, x));
	}

	private static function scanNumber() : Void {
		var start: Int = i - 1;
		var hasPoint: Bool = ( source.charAt(start) == "." );
		while ( inFile() ) {
			var c: String = get();

			if ( isTrueDigit(c) || c == "_" ) {
				next();
			} else
			if ( c == "." ) {
				if ( hasPoint ) {
					err("Got multiple decimal points");
					return;
				} else
				hasPoint = true;
				next();
			} else
			{
				break;
			}
		}
		while ( inFile() && isAlpha(get())) /* Consume optional suffixes (innovative new feature!!!!) (e.g. 10px, 500kph, 50x, 9plec) */ {
			next();
		}
		var lexeme: String = [for (c in start...i) source.charAt(c)].join("");
		var strippedLexeme: String = [for (c in lexeme.split("")) ( c != "_" ) ? c : ""].join(""); // rm underscores to make parser happy (I assume it wont like them)
		add(( hasPoint ) ? LITERAL_FLOAT(Std.parseFloat(strippedLexeme)) : LITERAL_INT(Std.parseInt(strippedLexeme)), lexeme);
	}

	private static function scanIdentifier() : Void {
		var start: Int = i - 1;
		while ( inFile() && isAlphaNumeric(get()) ) { next(); }
		var lexeme: String = [for (c in start...i) source.charAt(c)].join("");
		var t: TokenType = switch ( lexeme ) {
			case "const":    { DEC_CONST; }
			case "uniform":  { DEC_UNIFORM; }
			case "buffer":   { DEC_BUFFER; }

			case "if":       { IF; }
			case "else":     { ELSE; }
			case "while":    { WHILE; }
			case "break":    { BREAK; }
			case "continue": { CONTINUE; }
			case "return":   { RETURN; }
			case "pass":     { PASS; }
			case "define":   { FRAMELOOP_DEFINE; }
			// frameloop pass is secretly just pass
			case "over":     { FRAMELOOP_OVER; }

			case "void":     { TYPE_VOID; }
			case "float":    { TYPE_FLOAT; }
			case "int":      { TYPE_INT; }
			case "bool":     { TYPE_BOOL; }
			case "vec2":     { TYPE_VEC2; }
			case "vec3":     { TYPE_VEC3; }
			case "vec4":     { TYPE_VEC4; }
			case "ivec2":    { TYPE_IVEC2; }
			case "ivec3":    { TYPE_IVEC3; }
			case "ivec4":    { TYPE_IVEC4; }
			case "uvec2":    { TYPE_UVEC2; }
			case "uvec3":    { TYPE_UVEC3; }
			case "uvec4":    { TYPE_UVEC4; }

			case "TRUE":     { LITERAL_BOOL(true); }
			case "FALSE":    { LITERAL_BOOL(false); }

			case _: { IDENTIFIER(lexeme); }
		};
		add(t, lexeme);
	}

	private static function err(x: String) /* This is evil add() */ : Void {
		errors.push(new LexerError(x, line, col));
	}
}

class Token {
	public var type: TokenType;
	public var lexeme: String;
	public var line: Int;
	public var col: Int;

	public var isTypeDeclaration: Bool = false;
	public var isAssignment: Bool = false;
	public var isVec: Bool = false;
	public var isOp: Bool = false;

	public function new(a: TokenType, b: String, c: Int, d: Int) : Void {
		this.type = a;
		this.lexeme = b;
		this.line = c;
		this.col = d;

		/*
			Only reason there are multiple switches are because switches are exclusive. If you add a check for something
			here and it errors, add another switch i guess. If you want to clean this up I think there's a method for this
			maybe it's TokenType.match(a) ? I don't want to loose track of my brain working on parser rn so I might come back to this.
		*/

		switch (a) {
			case TYPE_BOOL | TYPE_FLOAT | TYPE_INT | TYPE_VEC2 | TYPE_VEC3 | TYPE_VEC4 | TYPE_IVEC2 | TYPE_IVEC3 | TYPE_IVEC4 | TYPE_UVEC2 | TYPE_UVEC3 | TYPE_UVEC4: {
				isTypeDeclaration = true;
			}

			case OP_ASSIGN | OP_ADD_ASSIGN | OP_SUB_ASSIGN | OP_MUL_ASSIGN | OP_DIV_ASSIGN | OP_FLOOR_DIV_ASSIGN | OP_MOD_ASSIGN:
				isAssignment = true;

			case _:
				// pass;
		}

		switch (a) { // Stupid exclusivity			
			case TYPE_IVEC2 | TYPE_IVEC3 | TYPE_IVEC4 | TYPE_VEC2 | TYPE_VEC3 | TYPE_VEC4 | TYPE_UVEC2 | TYPE_UVEC3 | TYPE_UVEC4:
				isVec = true;
			
			case OP_ADD | OP_SUB | OP_MUL | OP_DIV | OP_FLOOR_DIV | OP_MOD | OP_ASSIGN | OP_ADD_ASSIGN | OP_SUB_ASSIGN | OP_MUL_ASSIGN | OP_DIV_ASSIGN | OP_FLOOR_DIV_ASSIGN | OP_MOD_ASSIGN | OP_NOT | OP_AND | OP_EQ | OP_NEQ | OP_OR | OP_LT | OP_GT | OP_LTE | OP_GTE | OP_INC | OP_DEC:
				isOp = true;

			case _:
				// so, you got a wife?
		}
	}

	public function toString() : String {
		return '[$line:$col] $type ($lexeme)';
	}
}

class LexerError {
	public var message: String;
	public var line: Int;
	public var col: Int;

	public function new(a: String, b: Int, c: Int) : Void {
		this.message = a;
		this.line = b;
		this.col = c;
	}

	public function toString() : String {
		return '! Error at $line:$col ! : $message';
	}
}