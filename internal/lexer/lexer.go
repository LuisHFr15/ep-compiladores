package lexer

import (
	"fmt"
	"regexp"
	"sort"
	"strings"

	"ep-compiladores/internal/diagnostic"
	"ep-compiladores/internal/token"
)

const (
	codeStart     = 8
	codeEnd       = 72
	maxIdentifier = 61
)

var decimalCommaClause = regexp.MustCompile(`DECIMAL-POINT\s+IS\s+COMMA`)

type openLiteral struct {
	quote rune
	text  []rune
	line  int
	col   int
}

type Lexer struct {
	lines     []string
	stream    *TokenStream
	picture   bool
	debug     bool
	open      *openLiteral
	lastLn    int
	lastEnd   int
	pastIdent bool
	comma     bool
	free      bool
	base      int
}

func New(input string, debug bool) *Lexer {
	l := &Lexer{lines: strings.Split(input, "\n"), stream: &TokenStream{}, debug: debug}
	l.comma = declaresDecimalComma(l.lines)
	l.free = detectFree(l.lines)
	l.base = codeStart
	if l.free {
		l.base = 1
	}
	return l
}

func detectFree(lines []string) bool {
	for _, raw := range lines {
		line := []rune(strings.TrimRight(raw, "\r"))
		if strings.TrimSpace(string(line)) == "" {
			continue
		}
		if len(line) >= 7 && (line[6] == '*' || line[6] == '/') {
			continue
		}
		return len(line) >= 7 && (isLetter(line[6]) || isDigit(line[6])) && strings.TrimSpace(string(line[:6])) == ""
	}
	return false
}

func declaresDecimalComma(lines []string) bool {
	var b strings.Builder
	for _, raw := range lines {
		line := []rune(strings.TrimRight(raw, "\r"))
		if len(line) >= 7 && (line[6] == '*' || line[6] == '/') {
			continue
		}
		b.WriteString(strings.ToUpper(string(codeArea(line))))
		b.WriteByte(' ')
	}
	return decimalCommaClause.MatchString(b.String())
}

func (l *Lexer) Tokenize() *TokenStream {
	for i, raw := range l.lines {
		lineNo := i + 1
		line := []rune(strings.TrimRight(raw, "\r"))
		if l.free {
			if strings.HasPrefix(strings.TrimSpace(string(line)), ">>") {
				continue
			}
			l.scan(line, 0, lineNo)
			if l.open != nil {
				l.closeUnterminated()
			}
			l.markLineEnd(line, lineNo)
			continue
		}

		indicator := ' '
		if len(line) >= 7 {
			indicator = line[6]
		}
		switch indicator {
		case '*', '/':
			continue
		case 'D', 'd':
			if !l.debug {
				continue
			}
		case ' ', '-':
		default:
			if isMergeMarker(line) {
				l.errorf(lineNo, 1, "marcador de conflito de merge do git no fonte: resolva o conflito")
				continue
			}
			l.errorf(lineNo, 7, "indicador inválido na coluna 7: '%c'", indicator)
		}

		code := codeArea(line)
		pos := 0
		if l.open != nil {
			if indicator == '-' {
				pos = l.resumeLiteral(code, lineNo)
			} else {
				l.closeUnterminated()
			}
		} else if indicator == '-' {
			pos = l.continueWord(code)
		}
		l.scan(code, pos, lineNo)
		l.markLineEnd(code, lineNo)
	}

	if l.open != nil {
		l.closeUnterminated()
	}
	l.emit(token.EOF, "", len(l.lines), 1)

	d := l.stream.Diagnostics
	sort.SliceStable(d, func(i, j int) bool {
		if d[i].Line != d[j].Line {
			return d[i].Line < d[j].Line
		}
		return d[i].Col < d[j].Col
	})
	return l.stream
}

func (l *Lexer) scan(code []rune, i, lineNo int) {
	for i < len(code) {
		c := code[i]
		col := i + l.base

		switch {
		case c == ' ' || c == '\t':
			i++
		case c == '"' || c == '\'':
			l.open = &openLiteral{quote: c, text: []rune{c}, line: lineNo, col: col}
			i = l.readLiteral(code, i+1)
		case c == '*' && i+1 < len(code) && code[i+1] == '>':
			return
		case l.picture:
			i = l.readPicture(code, i, lineNo)
		case isDigit(c):
			i = l.readWord(code, i, lineNo)
		case isLetter(c) || (c == '_' && l.programNameContext()):
			i = l.readWord(code, i, lineNo)
		case (c == '+' || c == '-') && i+1 < len(code) && isDigit(code[i+1]) && !l.prevIsOperand():
			i = l.readWord(code, i, lineNo)
		case c == '-' && i+1 < len(code) && isLetter(code[i+1]):
			i = l.readWord(code, i, lineNo)
		case strings.ContainsRune("+-*/=<>", c):
			op := string(c)
			if i+1 < len(code) && ((c == '*' && code[i+1] == '*') || ((c == '<' || c == '>') && code[i+1] == '=')) {
				op += string(code[i+1])
			}
			l.emit(token.OPERATOR, op, lineNo, col)
			i += len(op)
		case c == '.':
			l.emit(token.PERIOD, ".", lineNo, col)
			i++
		case c == ',':
			l.emit(token.COMMA, ",", lineNo, col)
			i++
		case c == ';':
			l.emit(token.SEMICOLON, ";", lineNo, col)
			i++
		case c == ':':
			l.emit(token.COLON, ":", lineNo, col)
			i++
		case c == '(':
			l.emit(token.LPAREN, "(", lineNo, col)
			i++
		case c == ')':
			l.emit(token.RPAREN, ")", lineNo, col)
			i++
		default:
			if !l.inFreeText() {
				l.errorf(lineNo, col, "caractere inválido '%c'", c)
			}
			i++
		}
	}
}

func (l *Lexer) readWord(code []rune, i, lineNo int) int {
	start := i
	col := i + l.base
	allowUnderscore := l.programNameContext()

	i++
	for i < len(code) && isWordChar(code[i], allowUnderscore) {
		i++
	}

	if isNumber(code[start:i]) {
		dots := 0
		lexeme := ""
		if l.comma && i+1 < len(code) && code[i] == ',' && isDigit(code[i+1]) {
			j := i + 1
			for j < len(code) && isDigit(code[j]) {
				j++
			}
			lexeme = string(code[start:i]) + "." + string(code[i+1:j])
			i = j
		} else {
			for i+1 < len(code) && code[i] == '.' && isDigit(code[i+1]) {
				dots++
				i++
				for i < len(code) && isDigit(code[i]) {
					i++
				}
			}
			lexeme = string(code[start:i])
		}
		if dots > 1 {
			l.errorf(lineNo, col, "literal numérico inválido '%s': mais de um ponto decimal", lexeme)
		}
		l.emit(token.NUMBER, lexeme, lineNo, col)
		return i
	}

	word := strings.ToUpper(string(code[start:i]))
	t := token.LookupWord(word)
	if t == token.IDENT {
		l.validateIdentifier(word, lineNo, col)
	}
	l.emit(t, word, lineNo, col)
	if t == token.PIC || t == token.PICTURE {
		l.picture = true
	}
	return i
}

func (l *Lexer) readPicture(code []rune, i, lineNo int) int {
	start := i
	for i < len(code) && code[i] != ' ' && code[i] != '\t' {
		i++
	}
	end := i
	if end-start > 1 && code[end-1] == '.' {
		end--
	}

	l.picture = false
	if end > start && !(end-start == 1 && code[start] == '.') {
		l.emit(token.PICTURE_STRING, strings.ToUpper(string(code[start:end])), lineNo, start+l.base)
	} else {
		end = start
	}
	if end < i {
		l.emit(token.PERIOD, ".", lineNo, end+l.base)
	}
	return i
}

func (l *Lexer) readLiteral(code []rune, i int) int {
	for i < len(code) {
		c := code[i]
		l.open.text = append(l.open.text, c)
		i++
		if c == l.open.quote {
			if i < len(code) && code[i] == l.open.quote {
				l.open.text = append(l.open.text, code[i])
				i++
				continue
			}
			l.emit(token.STRING, string(l.open.text), l.open.line, l.open.col)
			l.open = nil
			return i
		}
	}
	for n := len(code); n < codeEnd-codeStart+1; n++ {
		l.open.text = append(l.open.text, ' ')
	}
	return i
}

func (l *Lexer) resumeLiteral(code []rune, lineNo int) int {
	i := 0
	for i < len(code) && (code[i] == ' ' || code[i] == '\t') {
		i++
	}
	if i < len(code) && code[i] == l.open.quote {
		return l.readLiteral(code, i+1)
	}
	l.errorf(lineNo, i+l.base, "continuação de literal deve iniciar com aspa (%c)", l.open.quote)
	l.closeUnterminated()
	return i
}

func (l *Lexer) markLineEnd(code []rune, lineNo int) {
	end := len(code)
	for end > 0 && (code[end-1] == ' ' || code[end-1] == '\t') {
		end--
	}
	l.lastLn = lineNo
	l.lastEnd = end + l.base
}

func (l *Lexer) continueWord(code []rune) int {
	n := len(l.stream.Tokens)
	if n == 0 {
		return 0
	}
	prev := &l.stream.Tokens[n-1]
	if prev.Line != l.lastLn || prev.Col+len([]rune(prev.Literal)) != l.lastEnd {
		return 0
	}
	if prev.Type != token.IDENT && !token.IsKeyword(prev.Type) {
		return 0
	}
	i := 0
	for i < len(code) && (code[i] == ' ' || code[i] == '\t') {
		i++
	}
	start := i
	for i < len(code) && isWordChar(code[i], false) {
		i++
	}
	if i == start || !isLetter(code[start]) && !isDigit(code[start]) {
		return 0
	}
	prev.Literal += strings.ToUpper(string(code[start:i]))
	prev.Type = token.LookupWord(prev.Literal)
	if prev.Type == token.IDENT {
		l.validateIdentifier(prev.Literal, prev.Line, prev.Col)
	}
	return i
}

func (l *Lexer) closeUnterminated() {
	o := l.open
	l.open = nil
	l.errorf(o.line, o.col, "literal alfanumérico não terminado: falta a aspa de fechamento (%c)", o.quote)
	l.emit(token.STRING, strings.TrimRight(string(o.text), " "), o.line, o.col)
}

func (l *Lexer) validateIdentifier(word string, lineNo, col int) {
	if n := len([]rune(word)); n > maxIdentifier {
		l.errorf(lineNo, col, "identificador '%s' excede %d caracteres (tem %d)", word, maxIdentifier, n)
	}
	if strings.HasPrefix(word, "-") {
		l.errorf(lineNo, col, "identificador '%s' não pode iniciar com hífen", word)
	}
	if strings.HasSuffix(word, "-") {
		l.errorf(lineNo, col, "identificador '%s' não pode terminar com hífen", word)
	}
}

func (l *Lexer) programNameContext() bool {
	t := l.stream.Tokens
	n := len(t)
	if n < 2 {
		return false
	}
	a, b := t[n-2], t[n-1]
	return (a.Type == token.PROGRAM_ID && b.Type == token.PERIOD) || (a.Literal == "END" && b.Literal == "PROGRAM")
}

func (l *Lexer) prevIsOperand() bool {
	t := l.stream.Tokens
	if len(t) == 0 {
		return false
	}
	switch t[len(t)-1].Type {
	case token.IDENT, token.NUMBER, token.STRING, token.RPAREN:
		return true
	}
	return false
}

func (l *Lexer) emit(t token.Type, literal string, line, col int) {
	if t == token.DIVISION {
		if n := len(l.stream.Tokens); n > 0 {
			switch l.stream.Tokens[n-1].Type {
			case token.ENVIRONMENT, token.DATA, token.PROCEDURE:
				l.pastIdent = true
			}
		}
	}
	l.stream.Tokens = append(l.stream.Tokens, token.Token{Type: t, Literal: literal, Line: line, Col: col})
}

func (l *Lexer) errorf(line, col int, format string, args ...any) {
	l.stream.Diagnostics = append(l.stream.Diagnostics, diagnostic.Diagnostic{
		Severity: diagnostic.Error,
		Line:     line,
		Col:      col,
		Message:  fmt.Sprintf(format, args...),
	})
}

func codeArea(line []rune) []rune {
	if len(line) < codeStart {
		return nil
	}
	end := codeEnd
	if len(line) < end {
		end = len(line)
	}
	return line[codeStart-1 : end]
}

func isNumber(r []rune) bool {
	start := 0
	if r[0] == '+' || r[0] == '-' {
		start = 1
	}
	if start == len(r) {
		return false
	}
	for _, c := range r[start:] {
		if !isDigit(c) {
			return false
		}
	}
	return true
}

func isDigit(c rune) bool {
	return c >= '0' && c <= '9'
}

func isLetter(c rune) bool {
	return (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')
}

func isWordChar(c rune, allowUnderscore bool) bool {
	if c == '_' {
		return allowUnderscore
	}
	return isLetter(c) || isDigit(c) || c == '-'
}

func isMergeMarker(line []rune) bool {
	text := string(line)
	for _, m := range []string{"<<<<<<<", "=======", ">>>>>>>"} {
		if strings.HasPrefix(text, m) {
			return true
		}
	}
	return false
}

func (l *Lexer) inFreeText() bool {
	if l.pastIdent {
		return false
	}
	t := l.stream.Tokens
	k := len(t) - 1
	for k >= 0 && t[k].Type != token.PERIOD {
		k--
	}
	if k < 1 || t[k-1].Type != token.IDENT || !token.IsIdentParagraph(t[k-1].Literal) {
		return false
	}
	return k == 1 || t[k-2].Type == token.PERIOD
}
