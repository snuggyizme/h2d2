package h2sl;

import h2sl.TreeNodes.VarDefModifier;
import h2sl.TreeNodes.Expr;
import h2sl.TreeNodes.GlslType;
import h2sl.Lexer.Token;
import h2sl.TreeNodes.Program;
import h2sl.Lexer.TokenType.*;
import h2sl.TreeNodes.Stat;
import h2sl.TreeNodes.DataType.*;
import h2sl.TreeNodes.Stat.*;
import h2sl.TreeNodes.DataType;

class Parser {
	private static var tokens: Array<Token>;
	private static var i: Int;

	private static var tree: Program;

	public static var errors: Array<ParserError>;

	public static function parse(input: Array<Token>) : Void {
		reset(input);
		
		while ( get().type != EOF ) {
			var token: Token = next(); // Advance!										/* Australia fair!!!!!.... no... I can't actually fuckin like you' */

			switch ( token.type ) {
				case DEC_CONST | DEC_UNIFORM | DEC_BUFFER:
					parseVarDec();
				case _:
					// pass
			}
		}
	}

	private static inline function reset(t: Array<Token>) : Void {
		tokens = t;
		i = 0;
		tree = new Program();
		errors = [];
	}
	
	private static inline function get(offset: Int = 0) : Token {
		return tokens[i + offset];
	}

	private static inline function next(steps: Int = 1) : Token {
		var firstConsumedToken: Token = tokens[i];
		i += steps;
		return firstConsumedToken;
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
			case TYPE_IVEC2: IVEC2;
			case TYPE_IVEC3: IVEC3;
			case TYPE_IVEC4: IVEC4;
			case TYPE_UVEC2: UVEC2;
			case TYPE_UVEC3: UVEC3;
			case TYPE_UVEC4: UVEC4;
			case _: VOID; // eenie meenie miney mo
		}
	}

	private static function parseExpr() : Expr {
		while ( ( get().type != EOF ) && ( get().type != SEMICOLON ) ) {
			var token: Token = next();
			
		}
		
	}

	private static function parseVec() {

	}

	private static function passeVarDec() : Void {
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
			return;
		}
		if ( typeToken.type == TYPE_VOID ) {
			err("Variables can not be assigned to type void");
			return;
		}
		// <- When adding samplers, here check and block sampler constants.
		switch ( get(2).type ) {
			case IDENTIFIER(_):
				// pass
			case _:
				err("Expected identifier after type declaration");
				return;
		}
		var name: String = get(2).lexeme; // Bit dirty, don't kill me
		var data: DataType = NORMAL_DATA(tokenToType(typeToken));

		if ( get(3).type == SEMICOLON ) {
			// No initializer

			if ( mod == VDM_CONST || mod == VDM_BUFFER ) {
				err('Definition of \'$modName\' requires inital value');
				return;
			}
			next(3);
			
			switch ( mod ) {
				case VDM_UNIFORM:
					add(STAT_UNIFORM_DEC(data, name));
				case VDM_NONE:
					add(STAT_VAR_DEC(data, name));
				case _:
					err("How did we get here");
			}
			return; // Finish happy after creating an uninitialized variable
		}
		if ( get(3).type != OP_ASSIGN ) {
			// = only. No += / -= / *= / /= / //= / %= as this is initial
			err("Expected '=' and initial assignment of variable");
			return;
		}
		
		next(3);
		var initExpr: Expr = parseExpr();

		if ( get(0).type != SEMICOLON ) {
			err("Expected ';' after variable declaration");
			return;
		}
		next();

		switch ( mod ) {
			case VDM_CONST:
				add(STAT_CONST_DEC(data, name, initExpr));
			case VDM_BUFFER:
				add(STAT_BUFFER_DEC(data, name, initExpr));
			case VDM_UNIFORM:
				err("Do not provide inital values to uniforms");
				return;
			case VDM_NONE:
				add(STAT_VAR_DEC(data, name, initExpr));
			case _:
				err("How did we get here");
		}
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
