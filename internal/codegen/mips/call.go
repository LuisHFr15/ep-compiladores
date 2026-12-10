package mips

import (
	"fmt"
	"strings"

	"ep-compiladores/internal/ast"
	"ep-compiladores/internal/semantic"
)

type callArg struct {
	arg   ast.CallArg
	param *semantic.Symbol
	size  int
	ref   *ast.Ref
	text  string
}

func (g *gen) argSize(r *ast.Ref) int {
	sym := g.symOf(r)
	if sym != nil && r.Start == nil && sym.Occurs > 0 && len(r.Subs) == 0 {
		return sym.Total()
	}
	return g.refSize(r)
}

func (g *gen) calleeAddr(reg string, u int, sym *semantic.Symbol) {
	g.ins("la %s, %s", reg, g.unitData(u))
	if off := sym.Addr(); off != 0 {
		g.ins("li $t8, %d", off)
		g.ins("addu %s, %s, $t8", reg, reg)
	}
}

func (g *gen) callStmt(s *ast.Call) {
	lit, ok := s.Target.(*ast.StrLit)
	if !ok {
		return
	}
	if s.Returning != nil {
		g.errf(s.Pos, "CALL ... RETURNING não é suportado")
		return
	}
	name := strings.ToUpper(strings.TrimSpace(lit.Value))
	u, found := g.names[name]
	if !found || u == 0 {
		g.moduleMissing(s, strings.TrimSpace(lit.Value))
		return
	}
	callee := g.units[u].Info
	var params []*semantic.Symbol
	if proc := callee.Program.Procedure; proc != nil {
		for _, nm := range proc.Using {
			params = append(params, callee.ByName(nm))
		}
	}

	var args []callArg
	for i, a := range s.Args {
		ca := callArg{arg: a}
		if i < len(params) {
			ca.param = params[i]
		}
		switch v := a.Value.(type) {
		case *ast.Ref:
			ca.ref = v
			ca.size = g.argSize(v)
		case *ast.StrLit:
			ca.text = v.Value
			ca.size = len([]byte(v.Value))
		case *ast.NumLit:
			ca.text = strings.TrimLeft(v.Text, "+-")
			ca.size = len(ca.text)
		default:
			g.errf(s.Pos, "argumento de CALL não suportado (use identificador ou literal)")
			return
		}
		if ca.param != nil && ca.param.Total() < ca.size {
			ca.size = ca.param.Total()
		}
		args = append(args, ca)
	}

	for _, ca := range args {
		if ca.param == nil || ca.size == 0 {
			continue
		}
		g.tmp = 0
		if ca.ref != nil {
			g.addrOf("$a1", ca.ref)
		} else {
			g.ins("la $a1, %s", g.strLabel(ca.text))
		}
		g.calleeAddr("$a0", u, ca.param)
		g.ins("li $a2, %d", ca.size)
		g.call("rt_memcpy")
	}

	g.ins("jal %s", g.unitEntry(u))

	for _, ca := range args {
		if ca.param == nil || ca.size == 0 || ca.ref == nil || ca.arg.Mode != "REFERENCE" {
			continue
		}
		g.tmp = 0
		g.addrOf("$a0", ca.ref)
		g.calleeAddr("$a1", u, ca.param)
		g.ins("li $a2, %d", ca.size)
		g.call("rt_memcpy")
	}
	if g.info.UsesReturn && g.info.ReturnCode != nil && callee.ReturnCode != nil {
		g.addrReg("$a0", g.info.ReturnCode.Addr())
		g.calleeAddr("$a1", u, callee.ReturnCode)
		g.ins("li $a2, %d", g.info.ReturnCode.Total())
		g.call("rt_memcpy")
	}
	if s.Except != nil && len(s.Except.Not) > 0 {
		g.stmts(s.Except.Not)
	}
}

func (g *gen) moduleMissing(s *ast.Call, name string) {
	if s.Except != nil && len(s.Except.On) > 0 {
		g.stmts(s.Except.On)
		return
	}
	if g.anyFiles() {
		g.call("rt_f_closeall")
	}
	g.ins("la $a0, %s", g.cstrLabel(fmt.Sprintf("libcob: error: module '%s' not found\n", name)))
	g.call("rt_module_missing")
}
