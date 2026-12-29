package h2sl;

import h2sl.Lexer.Token;

class TreeNodes {}

class Program {
	public var statements: Array<Stat>;
	public function new() {}
}

/* Stole ts out of these */
enum Operator {
	ADD; // + ( Also pos unary )
	SUB; // - ( Also neg unary ) 
	MUL; // *
	DIV; // /
	FLOOR_DIV; // // // Woah that looks funky
	MOD; // %
	ASSIGN; // =
	ADD_ASSIGN; // +=
	SUB_ASSIGN; // -=
	MUL_ASSIGN; // *=
	DIV_ASSIGN; // /=
	FLOOR_DIV_ASSIGN; // //=
	MOD_ASSIGN; // %=
	EQ; // ==
	NEQ; // !=
	LT; // <
	GT; // >
	LTE; // <=
	GTE; // >=
	INC; // ++
	DEC; // --
	AND; // &&
	OR; // ||
	NOT; // !
}

enum GlslType {
	VOID;
	FLOAT;
	INT;
	BOOL;
	VEC2;
	VEC3;
	VEC4;
	IVEC2;
	IVEC3;
	IVEC4;
	UVEC2;
	UVEC3;
	UVEC4;
}

enum Literal {
	FLOAT(value: Float);
	INT(value: Int);
	BOOL(value: Bool);
}

enum DataType {
	NORMAL_DATA(type: GlslType); // float
	ARRAY_DATA(element: GlslType, ?size: Int); // float[3]
}

enum Callee {
	FUNC(name: String); // sayHiToJeremy()
	TYPE(type: DataType); // vec3()
}

enum Expr {
	EXPR_LITERAL(value: Literal);
	EXPR_IDENTIFIER(name: String);
	EXPR_BUFFER_ACCESS(name: String);
	EXPR_BINARY(left: Expr, op: Operator, right: Expr);
	EXPR_CALL(callee: Callee, args: Array<Expr>);
	EXPR_ARRAY_ACCESS(target: Expr, index: Expr);
	EXPR_ARRAY_LITERAL(elements: Array<Expr>);
	EXPR_UNARY(op: Operator, operand: Expr);
	EXPR_UNARY_POST(operand: Expr, op: Operator);
	EXPR_PROPERTY_ACCESS(identifierBase: Expr, identifierAccess: Expr);
	EXPR_INFINITY;

	EXPR_ERR;
}

enum Stat {
	STAT_VAR_DEC(type: DataType, name: String, ?value: Expr);
	STAT_CONST_DEC(type: DataType, name: String, value: Expr);
	STAT_UNIFORM_DEC(type: DataType, name: String);
	STAT_BUFFER_DEC(type: DataType, name: String, value: Expr);
	STAT_ASSIGN(target: Expr, op: Operator, value: Expr);
	STAT_RETURN(value: Expr);
	STAT_PASS; // Genuinly the first empty one jesus
	STAT_IF(expression: Expr, block: Stat, ?elseBlock: Stat);
	STAT_WHILE(expression: Expr, block: Stat);
	STAT_BREAK;
	STAT_CONTINUE;
	STAT_BLOCK(statements: Array<Stat>);
	STAT_FRAMELOOP(times: Expr, block: Stat);
	STAT_INC(base: String);
	STAT_DEC(base: String);
	STAT_STANDALONE_EXPR(expression: Expr);

	STAT_ERR;
}

enum VarDefModifier {
	VDM_NONE;
	VDM_CONST;
	VDM_UNIFORM;
	VDM_BUFFER;
}

enum CallData {
	CD_SOME(callExpr: Expr);
	CD_ERR_NOT_A_COMMA;
	CD_ERR_NOT_AN_ARG;
	CD_ERR_TOO_MANY_ARGS;
}