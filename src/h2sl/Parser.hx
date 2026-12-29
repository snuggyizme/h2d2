package h2sl;

import h2sl.TreeNodes.Callee;
import h2sl.Lexer.TokenType;
import h2sl.TreeNodes.Operator;
import h2sl.TreeNodes.VarDefModifier;
import h2sl.TreeNodes.Expr;
import h2sl.TreeNodes.GlslType;
import h2sl.Lexer.Token;
import h2sl.TreeNodes.Program;
import h2sl.TreeNodes.Stat;
import h2sl.TreeNodes.DataType.*;
import h2sl.TreeNodes.Stat.*;
import h2sl.TreeNodes.DataType;
import h2sl.TreeNodes.CallData;

class Parser {
	private static inline final MAX_ARGS: Int = 32;

	//

	private static var tokens: Array<Token>;
	private static var i: Int;

	private static var tree: Program;

	public static var errors: Array<ParserError>;

	public static function parse(input: Array<Token>) : Void {
		reset(input);
		
		while ( get().type != EOF ) {
			add(parseStatement());
		}
	}

	private static function parseStatement() : Stat {
		var token: Token = get(); // Advance!										/* Australia fair!!!!!.... no... I can't actually fuckin like you' */
		/*
			Actually, don't advance. swapped next() to get() to let each path handle
			it's own consuming. Hungry motherfuckers they are,
		*/
		if ( token.isTypeDeclaration ) {
			return parseVarDec();
		}
		switch ( token.type ) {
			case DEC_CONST | DEC_UNIFORM | DEC_BUFFER:
				return parseVarDec();

			case IDENTIFIER(_name):
				var thing: Stat = STAT_STANDALONE_EXPR(parseIdentifier());
				
				next(); // Absorb ';'
				return thing;

			case BRACE_OPEN:
				return parseBlock();

			/* Try for either 'define pass over LITERAL_INT' or 'define pass' */
			case FRAMELOOP_DEFINE:
				if ( ! expect(PASS) ) {
					err("Expected 'over' after 'define'");
					return STAT_ERR;
				}

				if ( expect(FRAMELOOP_OVER) ) {
					// Set amount of iterations
					var amount: Expr = parseExpr();
					return STAT_FRAMELOOP(amount, parseBlock());
				}
				// Inf amount of iterations (brakeeee!!!!!! BRAAAKKKKEEE!!!!)
				next(1);
				return STAT_FRAMELOOP(EXPR_INFINITY, parseBlock());

			case _:
				next();
				err("Could not parse statement");
				return STAT_ERR;
		}
	}

	private static inline function reset(t: Array<Token>) : Void {
		tokens = t;
		i = 0;
		tree = new Program();
		errors = [];
	}
	
	private static inline function get(offset: Int = 0) : Token {
		if (
			tokens.length < (i + offset) ||
			0 > (i + offset)
		) {
			err("Out of bounds reach! Something caused the parser to try to read outside of your file");
		}
		return tokens[Std.int(Math.min(tokens.length - 1, Math.max(0, i + offset)))];
	}

	private static inline function next(steps: Int = 1) : Token {
		var firstConsumedToken: Token = tokens[i];
		i += steps;
		return firstConsumedToken;
	}

	private static inline function back(steps: Int = 1) : Token {
		return next(-steps); 
	}

	private static inline function add(statement: Stat) : Void {
		tree.statements.push(statement);
	}

	private static inline function err(message: String) : Void {
		errors.push(new ParserError(message, get().line, get().col, get()));
	}

	private static function tokenToType(token: Token) : GlslType {
		return switch ( token.type ) {
			case TYPE_VOID: VOID;
			case TYPE_FLOAT: FLOAT;
			case TYPE_INT: INT;
			case TYPE_BOOL: BOOL;
			case TYPE_VEC2: VEC2;
			case TYPE_VEC3: VEC3;
			case TYPE_VEC4: VEC4;
			case TYPE_IVEC2: IVEC2;
			case TYPE_IVEC3: IVEC3;
			case TYPE_IVEC4: IVEC4;
			case TYPE_UVEC2: UVEC2;
			case TYPE_UVEC3: UVEC3;
			case TYPE_UVEC4: UVEC4;
			case _: VOID; // eenie meenie miney mo
		}
	}

	private static function tokenToOp(token: Token) : Operator {
		return switch ( token.type ) {
			case OP_ADD: ADD;
			case OP_SUB: SUB;
			case OP_MUL: MUL;
			case OP_DIV: DIV;
			case OP_FLOOR_DIV: FLOOR_DIV;
			case OP_MOD: MOD;
			case OP_ASSIGN: ASSIGN;
			case OP_ADD_ASSIGN: ADD_ASSIGN;
			case OP_SUB_ASSIGN: SUB_ASSIGN;
			case OP_MUL_ASSIGN: MUL_ASSIGN;
			case OP_DIV_ASSIGN: DIV_ASSIGN;
			case OP_FLOOR_DIV_ASSIGN: FLOOR_DIV_ASSIGN;
			case OP_MOD_ASSIGN: MOD_ASSIGN;
			case OP_EQ: EQ;
			case OP_NEQ: NEQ;
			case OP_LT: LT;
			case OP_GT: GT;
			case OP_LTE: LTE;
			case OP_GTE: GTE;
			case OP_INC: INC;
			case OP_DEC: DEC;
			case OP_AND: AND;
			case OP_OR: OR;
			case OP_NOT: NOT;
			case _: null; // death
		}
	}

	private static function getPrecedence(type: TokenType) : Int {
		return switch ( type ) {
			case OP_OR: 1;
			case OP_AND: 2;
			case OP_EQ | OP_NEQ: 3;
			case OP_LT | OP_GT | OP_LTE | OP_GTE: 4;
			case OP_ADD | OP_SUB: 5;
			case OP_MUL | OP_DIV | OP_FLOOR_DIV | OP_MOD: 6;
			case _: -1;
		}
	}

	private static function strToType(x: String) {
		return switch ( x ) {
			case "float": FLOAT;
			case "int": INT;
			case "bool": BOOL;
			case "vec2": VEC2;
			case "vec3": VEC3;
			case "vec4": VEC4;
			case "ivec2": IVEC2;
			case "ivec3": IVEC3;
			case "ivec4": IVEC4;
			case "uvec2": UVEC2;
			case "uvec3": UVEC3;
			case "uvec4": UVEC4;
			case _: null; // again uh, random bullshit go!
		}
	}

	private static function parseExpr(minPrec: Int = 0) : Expr {
		var left: Expr = parsePrefix();
		
		while ( true ) {
			var precedence: Int = getPrecedence(get().type);

									  /* not ann operator */
			if ( precedence < minPrec || precedence == -1 ) {
				break;
			}
			
			var operatorToken: Token = next();
			if ( ! operatorToken.isOp ) {
				err("Expected operator, got ");
				return EXPR_ERR;
			}
			if ( operatorToken.isAssignment ) {
				err("Cannot assign in expression");
				return EXPR_ERR;
			}

			var right: Expr = parseExpr(precedence + 1);
			left = EXPR_BINARY(left, tokenToOp(operatorToken), right);
		}

		return left;
	}

	private static function parseBlock() : Stat {
		// Please start at:
		// <{> stuff; stuff; stuff; }
		/*
			^ that's half a note to every time this function is called and also a note
			to the function. Please, work how I intend.
		*/
		
		next();

		var stats: Array<Stat> = [];
		
		while ( true ) {
			if ( get().type == BRACE_CLOSE ) {
				next();
				break;
			}
			stats.push(parseStatement());
		}
		return STAT_BLOCK(stats);
	}

	private static inline function parseAccess(accessThis: Expr) : Expr {
		var shouldBeAnotherIdentifier: Token = next();
		return switch ( shouldBeAnotherIdentifier.type ) /* { KILL EVERYONE (ultrakill music is like relevant rn )}) */ {
			case IDENTIFIER(name): EXPR_PROPERTY_ACCESS(accessThis, EXPR_IDENTIFIER(name));
			case _: err('Expected property name to access on base \'${accessThis.getName() /* not cool but fine */}\''); EXPR_ERR;
		}
	}

	private static function parseIdentifier() : Expr {
		var identifier: Token = next();

		var token: Token = next();

		switch ( token.type ) {
			case PAREN_OPEN:
				var call: Expr = getCall(identifier.lexeme);

				// Now, all below has a garunteed correct function call:

				if ( get().type == DOT ) {
					// 'callee(blah).googoo'
					next();
					return parseAccess(call);
				}
				return call; // 'callee(blah)'
			
			case DOT:
				return parseAccess(EXPR_IDENTIFIER(identifier.lexeme)); // 'goo.goo'
			
			case OP_INC:
				return EXPR_UNARY_POST(EXPR_IDENTIFIER(identifier.lexeme), INC); // 'x++'
			
			case OP_DEC:
				return EXPR_UNARY_POST(EXPR_IDENTIFIER(identifier.lexeme), DEC); // 'x--'

			case _:
				back(); // Oops got a bit hungy
				return EXPR_IDENTIFIER(identifier.lexeme); // 'pluh'
		}
	}
	
	/*
		⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆⬆
		These two functions are too similar, surely mergable with effort but I'm not in the mood to fix it.
		They started mergable but nonfunctional. I feel unoptimized and upset
		⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇⬇
	*/

	private static function parseTypeName() : Expr {
		var typeName: Token = get();

		if ( ! expect(PAREN_CLOSE) ) {
			err("Expected ')'"); // What? Aren't we here: `type<<(>>1.0, 1.0, 1.0).x`
		}

		var call: Expr = getCall(typeName.lexeme);

		if ( get().type == DOT ) {
			// type(blah).googoo
			next();
			return parseAccess(call);
		}
		return call; // type(blah)
	}

	private static function getCall(calleeName: String) : Expr {
		return switch ( parseCall(calleeName) ) {
			case CD_ERR_NOT_A_COMMA:
				err("Expected comma after function parameter");
				EXPR_ERR;
			case CD_ERR_NOT_AN_ARG:
				err("Expected expression for function parameter");
				EXPR_ERR;
			case CD_ERR_TOO_MANY_ARGS:
				err("Something went wrong, or you are trying to call a function with 32 or more arguments. Please stop");
				EXPR_ERR;
			case CD_SOME(callExpr):
				callExpr;
		}
	}

	/* should be called when pointer is at the <angle braces>:
		foo ( <thing> , other , thing , googoo , gaga )
	*/
	private static function parseCall(calleeName: String) : CallData {
		var args: Array<Expr> = [];

		for ( i in 0...(MAX_ARGS + 1) ) {
			if ( i == MAX_ARGS ) {
				return CD_ERR_TOO_MANY_ARGS;
			}

			var upcoming: TokenType = get(1).type;

			// Empty call ('foo()'), need to check that arg 0 isnt a closing parenthesis:
			if ( i == 0 && get().type == PAREN_CLOSE ) {
				break;
			}
			
			var arg: Expr = parseExpr();

			if ( arg == null ) {
				return CD_ERR_NOT_AN_ARG;
			}

			args.push(arg);

			// NOW break if we see ) coming up (the ball just keeps getting bigger and bigger...)
			// AFFFFTERRRR we parse the arg
			if ( upcoming == PAREN_CLOSE ) {
				break;
			}

												/* ignore if next is close paren to not force trailing */
			var commaToken: Token = next();     /* comma (still allows it! better than raw glsl!!!! :PPP) */
			if ( ( commaToken.type != COMMA ) && ( get(-1).type != PAREN_CLOSE )) { /* <------/  */
				return CD_ERR_NOT_A_COMMA;
			}
		}

		next(); // He ATE them // Consume ')'

		var isTypeConstructor: Bool = ( strToType(calleeName) != null );

		return CD_SOME(
			EXPR_CALL(
				( isTypeConstructor ) ? TYPE(NORMAL_DATA(strToType(calleeName))) : FUNC(calleeName),
				args,
			)
		);
	}

	private static function parsePrefix() : Expr {
		var token: Token = next();

		if ( token.isTypeDeclaration ) {
			back();
			return parseTypeName();
		}

		return switch ( token.type ) {
			case LITERAL_INT(value):
				EXPR_LITERAL(INT(value));

			case LITERAL_FLOAT(value):
				EXPR_LITERAL(FLOAT(value));
			
			case LITERAL_BOOL(value):
				EXPR_LITERAL(BOOL(value));
			
			case IDENTIFIER(_name):
				back();
				parseIdentifier();
			
			case PAREN_OPEN:
				var expression: Expr = parseExpr();
				if ( next().type != PAREN_CLOSE ) {
					err("Expected ')' after expression in parenthesis");
					return EXPR_ERR;
				}
				expression;
			
			case OP_NOT | OP_ADD | OP_SUB:
				var operand: Expr = parseExpr(7);
				EXPR_UNARY(tokenToOp(token), operand);
			
			case DOLLAR: // $bufferAccess
				if ( expect(IDENTIFIER("")) ) {
					var identifierToken: Token = next(); // I cbf to check these anymore. I think we advance.
					var identifier: Expr = parseIdentifier();
					
					EXPR_BUFFER_ACCESS(identifierToken.lexeme); // <- not going to be nice about this 521/29/12/26
				} else
				{
					err("Expected identifier after $ in buffer access expression");
					return EXPR_ERR;
				}
				
			
			case _:
				err("Expected expression");
				null;
		}
	}

	private static function parseVec() {

	}

	private static function parseVarDec() : Stat {
		var mod: VarDefModifier = switch ( get(0).type ) {
			case DEC_CONST: VDM_CONST;
			case DEC_UNIFORM: VDM_UNIFORM;
			case DEC_BUFFER: VDM_BUFFER;
			case _: VDM_NONE;
		}
		var modName: String = mod.getName().substr(4).toLowerCase();

		var typeToken: Token = get(1); // Arrays have to change this up a lot :|
		if ( ! typeToken.isTypeDeclaration ) {
			if ( mod == VDM_NONE ) {
				err("Expected variable type declaration");
			} else
			{
				err('Expected variable type declaration after \'$modName}\'');
			}
			return STAT_ERR;
		}
		if ( typeToken.type == TYPE_VOID ) {
			err("Variables can not be assigned to type void");
			return STAT_ERR;
		}
		// <- When adding samplers, here check and block sampler constants.
		switch ( get(2).type ) {
			case IDENTIFIER(_):
				// pass
			case _:
				err("Expected identifier after type declaration");
				return STAT_ERR;
		}
		var name: String = get(2).lexeme; // Bit dirty, don't kill me
		var data: DataType = NORMAL_DATA(tokenToType(typeToken));

		if ( get(3).type == SEMICOLON ) {
			// No initializer

			if ( mod == VDM_CONST || mod == VDM_BUFFER ) {
				err('Definition of \'$modName\' requires inital value');
				return STAT_ERR;
			}
			next(4); // i dont know if i can step that far in one jump, my legs aint that long
			
			switch ( mod ) {
				case VDM_UNIFORM:
					return(STAT_UNIFORM_DEC(data, name));
				case VDM_NONE:
					return(STAT_VAR_DEC(data, name));
				case _:
					err("How did we get here");
			}
			return STAT_ERR; // Finish happy after creating an uninitialized variable
		}
		if ( get(3).type != OP_ASSIGN ) {
			// = only. No += / -= / *= / /= / //= / %= as this is initial
			err("Expected '=' and initial assignment of variable");
			return STAT_ERR;
		}
		
		next(3);
		var initExpr: Expr = parseExpr();

		if ( get(0).type != SEMICOLON ) {
			err("Expected ';' after variable declaration");
			return STAT_ERR;
		}
		next();

		switch ( mod ) {
			case VDM_CONST:
				return(STAT_CONST_DEC(data, name, initExpr));
			case VDM_BUFFER:
				return(STAT_BUFFER_DEC(data, name, initExpr));
			case VDM_UNIFORM:
				err("Do not provide inital values to uniforms");
				return STAT_ERR;
			case VDM_NONE:
				return(STAT_VAR_DEC(data, name, initExpr));
			case _:
				err("How did we get here");
		}
	}

	private static inline function expect(t: TokenType) : Bool {
		/*
			WHY DIDNT I THINK ABOUT MAKING THIS BEFORE?????!!!!!!!!!?!??!?!???!1!??! IM MAD! IVE BEEN DOING IT MANUALLY EACH TIME
			LIKE A BLITHERING IDIOT

			and it turns out its quite annoying to make this anyway, you can't match against variables or even do ==
			if you have enums with arguments
			#FIXME make this be sure that the arguments are eq
		*/
		return ( next().type.getIndex() == t.getIndex() );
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