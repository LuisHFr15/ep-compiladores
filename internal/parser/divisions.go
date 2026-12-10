package parser

import (
	"strconv"

	"ep-compiladores/internal/ast"
	"ep-compiladores/internal/token"
)

func (p *Parser) expectAnyWord(what string) string {
	cur := p.cur()
	if !isWordToken(cur) {
		p.fail("esperado %s, encontrado %s", what, p.describe(cur))
	}
	p.pos++
	return cur.Literal
}

func (p *Parser) parseEnvironment() *ast.EnvironmentDivision {
	env := &ast.EnvironmentDivision{}
	p.guard(func() {
		p.expectWord("ENVIRONMENT")
		p.expect(token.DIVISION)
		p.expect(token.PERIOD)
	})
	for !p.atEOF() && !p.isDivision("DATA") && !p.isDivision("PROCEDURE") {
		p.guard(func() { p.envSentence(env) })
	}
	return env
}

func (p *Parser) envSentence(env *ast.EnvironmentDivision) {
	switch {
	case (p.isWord("CONFIGURATION") || p.isWord("INPUT-OUTPUT")) && p.peek(1).Type == token.SECTION:
		p.pos += 2
		p.expect(token.PERIOD)
	case p.isWord("SOURCE-COMPUTER") || p.isWord("OBJECT-COMPUTER"):
		p.syncPeriod()
		p.syncPeriod()
	case p.isWord("SPECIAL-NAMES") || p.isWord("FILE-CONTROL"):
		p.pos++
		p.expect(token.PERIOD)
	case p.isWord("DECIMAL-POINT"):
		p.pos++
		p.acceptWord("IS")
		p.expectWord("COMMA")
		p.expect(token.PERIOD)
		env.DecimalComma = true
	case p.isWord("SELECT"):
		env.Files = append(env.Files, p.parseSelect())
	case p.isWord("CRT") || p.isWord("CURSOR"):
		p.fail("%s (terminal de tela) não é suportado pelo cobolc", p.cur().Literal)
	default:
		p.fail("sentença inesperada na ENVIRONMENT DIVISION: %s", p.describe(p.cur()))
	}
}

func (p *Parser) parseSelect() *ast.Select {
	sel := &ast.Select{Pos: p.here()}
	p.pos++
	sel.Name = p.expectIdent("nome do arquivo").Text
	p.expectWord("ASSIGN")
	p.acceptWord("TO")
	switch cur := p.cur(); cur.Type {
	case token.STRING:
		sel.Assign = unquote(cur.Literal)
	case token.IDENT:
		sel.Assign = cur.Literal
		sel.AssignIsName = true
	default:
		p.fail("esperado destino físico do arquivo, encontrado %s", p.describe(cur))
	}
	p.pos++

	for p.cur().Type != token.PERIOD {
		switch {
		case p.acceptWord("ORGANIZATION"):
			p.acceptWord("IS")
			if p.acceptWord("LINE") {
				p.expectWord("SEQUENTIAL")
				sel.Organization = "LINE SEQUENTIAL"
			} else {
				sel.Organization = p.expectAnyWord("organização do arquivo")
			}
		case p.acceptWord("ACCESS"):
			p.acceptWord("MODE")
			p.acceptWord("IS")
			sel.Access = p.expectAnyWord("modo de acesso")
		case p.acceptWord("RECORD"):
			p.acceptWord("KEY")
			p.acceptWord("IS")
			n := p.expectIdent("chave do registro")
			sel.RecordKey = &n
		case p.acceptWord("ALTERNATE"):
			p.expectWord("RECORD")
			p.acceptWord("KEY")
			p.acceptWord("IS")
			n := p.expectIdent("chave alternativa")
			sel.AltKeys = append(sel.AltKeys, &n)
			if p.acceptWord("WITH") {
				p.expectWord("DUPLICATES")
			}
		case p.acceptWord("FILE"):
			p.expectWord("STATUS")
			p.acceptWord("IS")
			n := p.expectIdent("variável de FILE STATUS")
			sel.Status = &n
		default:
			p.fail("cláusula inesperada em SELECT: %s", p.describe(p.cur()))
		}
	}
	p.expect(token.PERIOD)
	return sel
}

type dataState struct {
	section string
	fd      *ast.FileDesc
	stack   []*ast.DataItem
}

func (p *Parser) parseData() *ast.DataDivision {
	d := &ast.DataDivision{}
	st := &dataState{}
	p.guard(func() {
		p.expectWord("DATA")
		p.expect(token.DIVISION)
		p.expect(token.PERIOD)
	})
	for !p.atEOF() && !p.isDivision("PROCEDURE") {
		p.guard(func() { p.dataSentence(d, st) })
	}
	return d
}

func (p *Parser) dataSentence(d *ast.DataDivision, st *dataState) {
	switch {
	case (p.isWord("FILE") || p.isWord("WORKING-STORAGE") || p.isWord("LINKAGE")) && p.peek(1).Type == token.SECTION:
		st.section = p.cur().Literal
		st.stack = nil
		st.fd = nil
		p.pos += 2
		p.expect(token.PERIOD)
	case p.isWord("FD"):
		fd := &ast.FileDesc{Pos: p.here()}
		p.pos++
		fd.Name = p.expectIdent("nome do arquivo").Text
		st.fd = fd
		st.stack = nil
		d.Files = append(d.Files, fd)
		p.syncPeriod()
	case p.cur().Type == token.NUMBER:
		item := p.parseDataItem()
		p.attach(d, st, item)
	case p.isWord("SCREEN") && p.peek(1).Type == token.SECTION:
		p.diags = append(p.diags, errorAt(p.here(), "SCREEN SECTION não é suportada pelo cobolc (entrada e saída por tela)"))
		p.skipToProcedure()
	case p.isWord("EXEC") || p.isWord("EXECUTE"):
		p.diags = append(p.diags, errorAt(p.here(), "EXEC SQL/CICS não é suportado pelo cobolc"))
		p.skipExec()
		p.accept(token.PERIOD)
	default:
		p.fail("sentença inesperada na DATA DIVISION: %s", p.describe(p.cur()))
	}
}

func (p *Parser) skipToProcedure() {
	for !p.atEOF() && !p.isDivision("PROCEDURE") {
		p.pos++
	}
}

func (p *Parser) skipExec() {
	for !p.atEOF() && !p.isWord("END-EXEC") {
		p.pos++
	}
	p.acceptWord("END-EXEC")
}

func (p *Parser) attach(d *ast.DataDivision, st *dataState, item *ast.DataItem) {
	if item.Level == 88 {
		if len(st.stack) == 0 {
			p.diags = append(p.diags, errorAt(item.Pos, "item de nível 88 sem item condicionado"))
			return
		}
		owner := st.stack[len(st.stack)-1]
		owner.Conds = append(owner.Conds, item)
		return
	}
	if item.Level == 1 || item.Level == 77 {
		st.stack = []*ast.DataItem{item}
		switch {
		case st.section == "FILE" && st.fd != nil:
			st.fd.Records = append(st.fd.Records, item)
		case st.section == "LINKAGE":
			d.Linkage = append(d.Linkage, item)
		default:
			d.Working = append(d.Working, item)
		}
		return
	}
	for len(st.stack) > 0 && st.stack[len(st.stack)-1].Level >= item.Level {
		st.stack = st.stack[:len(st.stack)-1]
	}
	if len(st.stack) == 0 {
		p.diags = append(p.diags, errorAt(item.Pos, "item de nível %02d sem grupo pai (nível 01)", item.Level))
		return
	}
	parent := st.stack[len(st.stack)-1]
	parent.Children = append(parent.Children, item)
	st.stack = append(st.stack, item)
}

var clauseWords = map[string]bool{
	"VALUE": true, "VALUES": true, "USAGE": true, "OCCURS": true, "INDEXED": true,
	"COMP": true, "COMP-3": true, "COMPUTATIONAL": true, "BINARY": true,
	"REDEFINES": true, "ASCENDING": true, "DESCENDING": true, "COMP-5": true, "PACKED-DECIMAL": true,
}

var usageWords = map[string]bool{
	"COMP": true, "COMP-3": true, "COMPUTATIONAL": true, "COMPUTATIONAL-3": true, "BINARY": true,
	"COMP-5": true, "COMPUTATIONAL-5": true, "COMP-4": true, "COMPUTATIONAL-4": true, "PACKED-DECIMAL": true,
}

var figurative = map[string]string{
	"ZERO": "ZERO", "ZEROS": "ZERO", "ZEROES": "ZERO",
	"SPACE": "SPACE", "SPACES": "SPACE",
	"LOW-VALUE": "LOW-VALUE", "LOW-VALUES": "LOW-VALUE",
	"HIGH-VALUE": "HIGH-VALUE", "HIGH-VALUES": "HIGH-VALUE",
	"QUOTE": "QUOTE", "QUOTES": "QUOTE",
}

func (p *Parser) parseDataItem() *ast.DataItem {
	pos := p.here()
	lvlTok := p.expect(token.NUMBER)
	level, err := strconv.Atoi(lvlTok.Literal)
	if err != nil || level < 1 || (level > 49 && level != 77 && level != 88) {
		p.pos--
		p.fail("nível de dado não suportado: %s", lvlTok.Literal)
	}
	item := &ast.DataItem{Pos: pos, Level: level}

	if cur := p.cur(); cur.Type == token.IDENT && !clauseWords[cur.Literal] {
		if cur.Literal != "FILLER" {
			item.Name = cur.Literal
		}
		p.pos++
	}

	for p.cur().Type != token.PERIOD {
		cur := p.cur()
		switch {
		case cur.Type == token.PIC || cur.Type == token.PICTURE:
			p.pos++
			p.acceptWord("IS")
			item.Pic = p.expect(token.PICTURE_STRING).Literal
		case p.acceptWord("USAGE"):
			p.acceptWord("IS")
			item.Usage = p.expectAnyWord("tipo de uso")
		case isWordToken(cur) && usageWords[cur.Literal]:
			item.Usage = cur.Literal
			p.pos++
		case p.acceptWord("REDEFINES"):
			item.Redefines = p.expectIdent("nome do item redefinido").Text
		case p.isWord("VALUE") || p.isWord("VALUES"):
			p.pos++
			if !p.acceptWord("IS") {
				p.acceptWord("ARE")
			}
			if item.Level == 88 {
				item.Values = p.parseValueRanges()
			} else {
				item.Value = p.parseValue()
			}
		case p.acceptWord("OCCURS"):
			n, err := strconv.Atoi(p.expect(token.NUMBER).Literal)
			if err != nil {
				p.pos--
				p.fail("quantidade inválida em OCCURS")
			}
			item.Occurs = n
			p.acceptWord("TIMES")
			for p.isWord("ASCENDING") || p.isWord("DESCENDING") {
				p.pos++
				p.acceptWord("KEY")
				p.acceptWord("IS")
				for p.cur().Type == token.IDENT && !clauseWords[p.cur().Literal] {
					p.pos++
				}
			}
			if p.acceptWord("INDEXED") {
				p.acceptWord("BY")
				for p.cur().Type == token.IDENT && !clauseWords[p.cur().Literal] {
					item.Indexes = append(item.Indexes, p.cur().Literal)
					p.pos++
				}
			}
		default:
			p.fail("cláusula inesperada na declaração de dados: %s", p.describe(cur))
		}
	}
	p.expect(token.PERIOD)
	return item
}

func (p *Parser) parseValueRanges() []ast.ValueRange {
	var out []ast.ValueRange
	for p.cur().Type == token.NUMBER || p.cur().Type == token.STRING || p.isFigurative() || p.isWord("ALL") {
		r := ast.ValueRange{From: p.parseValue()}
		if p.acceptWord("THRU") || p.acceptWord("THROUGH") {
			r.To = p.parseValue()
		}
		out = append(out, r)
		p.accept(token.COMMA)
	}
	if len(out) == 0 {
		p.fail("esperado valor em item de nível 88, encontrado %s", p.describe(p.cur()))
	}
	return out
}

func (p *Parser) parseValue() *ast.Value {
	if p.isWord("ALL") {
		p.pos++
		if cur := p.cur(); cur.Type == token.STRING {
			p.pos++
			return &ast.Value{Kind: ast.ValueAll, Text: unquote(cur.Literal)}
		}
	}
	cur := p.cur()
	if cur.Type == token.OPERATOR && (cur.Literal == "-" || cur.Literal == "+") && p.peek(1).Type == token.NUMBER {
		p.pos += 2
		sign := ""
		if cur.Literal == "-" {
			sign = "-"
		}
		return &ast.Value{Kind: ast.ValueNumber, Text: sign + p.tokens[p.pos-1].Literal}
	}
	switch {
	case cur.Type == token.NUMBER:
		p.pos++
		return &ast.Value{Kind: ast.ValueNumber, Text: cur.Literal}
	case cur.Type == token.STRING:
		p.pos++
		return &ast.Value{Kind: ast.ValueString, Text: unquote(cur.Literal)}
	case isWordToken(cur) && figurative[cur.Literal] != "":
		p.pos++
		return &ast.Value{Kind: ast.ValueFigurative, Text: figurative[cur.Literal]}
	}
	p.fail("esperado valor inicial, encontrado %s", p.describe(cur))
	return nil
}
