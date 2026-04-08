%filenames = "scanner"

/*
  * Please don't modify the lines above.
*/

 /* You can add lex definitions here. */
digit [0-9]
letter [a-zA-Z]
id {letter}[a-zA-Z0-9_]*

%x COMMENT STR IGNORE

%%
 /* reserved words */
"array" {adjust(); return Parser::ARRAY;}
"if"       {adjust(); return Parser::IF;}
"then"     {adjust(); return Parser::THEN;}
"else"     {adjust(); return Parser::ELSE;}
"while"    {adjust(); return Parser::WHILE;}
"for"      {adjust(); return Parser::FOR;}
"to"       {adjust(); return Parser::TO;}
"do"       {adjust(); return Parser::DO;}
"let"      {adjust(); return Parser::LET;}
"in"       {adjust(); return Parser::IN;}
"end"      {adjust(); return Parser::END;}
"of"       {adjust(); return Parser::OF;}
"break"    {adjust(); return Parser::BREAK;}
"nil"      {adjust(); return Parser::NIL;}
"function" {adjust(); return Parser::FUNCTION;}
"var"      {adjust(); return Parser::VAR;}
"type"     {adjust(); return Parser::TYPE;}

"<>"    {adjust(); return Parser::NEQ;}
"<="    {adjust(); return Parser::LE;}
">="    {adjust(); return Parser::GE;}
":="    {adjust(); return Parser::ASSIGN;}
"="     {adjust(); return Parser::EQ;}

","     {adjust(); return Parser::COMMA;}
":"     {adjust(); return Parser::COLON;}
";"     {adjust(); return Parser::SEMICOLON;}
"("     {adjust(); return Parser::LPAREN;}
")"     {adjust(); return Parser::RPAREN;}
"["     {adjust(); return Parser::LBRACK;}
"]"     {adjust(); return Parser::RBRACK;}
"{"     {adjust(); return Parser::LBRACE;}
"}"     {adjust(); return Parser::RBRACE;}
"."     {adjust(); return Parser::DOT;}
"+"     {adjust(); return Parser::PLUS;}
"-"     {adjust(); return Parser::MINUS;}
"*"     {adjust(); return Parser::TIMES;}
"/"     {adjust(); return Parser::DIVIDE;}
"<"     {adjust(); return Parser::LT;}
">"     {adjust(); return Parser::GT;}
"&"     {adjust(); return Parser::AND;}
"|"     {adjust(); return Parser::OR;}


{digit}+    {adjust(); return Parser::INT;}
{id}    {adjust(); return Parser::ID;}

/* comment */
"/*" {adjustStr(); comment_level_ = 1; begin(StartCondition_::COMMENT);}
<COMMENT>{
    "/*" {adjustStr(); comment_level_++;}
    "*/" {adjustStr(); comment_level_--; if (comment_level_ == 0) begin(StartCondition_::INITIAL);}
    \n   {adjustStr(); errormsg_->Newline();}
    .    {adjustStr();}
    <<EOF>>        { Error(GetTokPos(), "Unclosed comment");
                     return Parser::END;
                   }
}

/* string */
\" { adjust(); string_buf_.clear(); begin(StartCondition_::STR); }

<STR>{
    \\\" { adjustStr(); string_buf_ += '\"'; }
    \\n  { adjustStr(); string_buf_ += '\n'; }
    \\t  { adjustStr(); string_buf_ += '\t'; }
    \\\\ { adjustStr(); string_buf_ += '\\'; }

    \\[0-9]{3} {
        adjustStr();
        int val = std::stoi(matched().substr(1)); 
        string_buf_ += static_cast<char>(val);
    }

    \\\^[A-Z] {
        adjustStr();
        string_buf_ += static_cast<char>(matched()[2] - 'A' + 1);
    }

    \\ { adjustStr(); begin(StartCondition_::IGNORE); }

    \" {
        adjustStr();
        setMatched(string_buf_); 
        begin(StartCondition_::INITIAL);
        return Parser::STRING; 
    }

    \n {
        Error(GetTokPos(), "Newline in string");
        errormsg_->Newline();
        adjustStr();
    }

    <<EOF>> {
        Error(GetTokPos(), "Unclosed string");
        begin(StartCondition_::INITIAL);
        return Parser::END;
    }

    . { adjustStr(); string_buf_ += matched(); }
}


<IGNORE>{
    \\ { adjustStr(); begin(StartCondition_::STR); }
    \n { adjustStr(); errormsg_->Newline(); }       
    [ \t\f] { adjustStr(); } 
    .  { }
}
 /*
  * skip white space chars.
  * space, tabs and LF
  */
[ \t]+ {adjust();}
\n {adjust(); errormsg_->Newline();}

 /* illegal input */
<<<<<<< HEAD
. {adjust(); errormsg_->Error(errormsg_->tok_pos_, "illegal token");}
=======
. {adjust(); errormsg_->Error(errormsg_->tok_pos_, "illegal token");}
>>>>>>> lab2
