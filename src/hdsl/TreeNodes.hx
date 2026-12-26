package hdsl;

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

enum Literal {
	FLOAT(value: Float);
	INT(value: Int);
	BOOL(value: Bool);
}

enum DataType {
	NAMED(name: String); // float
	ARRAY(element: DataType, ?size: Int); // float[3]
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
}

enum Stat {
	STAT_VAR_DEC(type: DataType, name: String, ?value: Expr);
	STAT_ASSIGN(target: Expr, op: Operator, value: Expr);
	STAT_RETURN(value: Expr);
	STAT_PASS; // Genuinly the first empty one jesus
	STAT_IF(expression: Expr, block: Stat, ?elseBlock: Stat);
	STAT_WHILE(expression: Expr, block: Stat);
	STAT_BREAK;
	STAT_CONTINUE;
	STAT_BLOCK(statements: Array<Stat>);
	STAT_REPEAT(while: Expr, do: Stat);
}