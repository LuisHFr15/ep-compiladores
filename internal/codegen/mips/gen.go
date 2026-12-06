package mips

import (
	"errors"
	"fmt"
	"strings"

	"ep-compiladores/internal/ast"
	"ep-compiladores/internal/semantic"
)

var routineGroup = map[string]string{
	"rt_print": "core", "rt_print_nl": "core", "rt_print_signed": "core", "rt_print_index": "core", "rt_print_num": "core",
	"rt_readline": "core", "rt_exit": "core",
	"rt_move_alnum": "str", "rt_fill": "str", "rt_cmp_alnum": "str", "rt_cmp_fill": "str",
	"rt_upper": "str", "rt_reverse": "str", "rt_accept_alnum": "str", "rt_is_numeric": "str",
	"rt_load": "num", "rt_store": "num", "rt_add": "num", "rt_sub": "num", "rt_mul": "num",
	"rt_div": "num", "rt_pow": "num", "rt_cmp": "num", "rt_neg": "num", "rt_num_to_int": "num",
	"rt_num_from_int": "num", "rt_accept_num": "num", "rt_copy": "num", "rt_get_int": "num",
	"rt_put_int": "num", "rt_load_alnum": "num", "rt_inspect": "inspect", "rt_unstr_next": "str", "rt_memcpy": "str", "rt_module_missing": "str",
	"rt_f_open": "file", "rt_f_close": "file", "rt_f_read": "file", "rt_f_readkey": "file", "rt_f_write": "file", "rt_f_start": "file",
	"rt_f_check": "file", "rt_f_closeall": "file", "rt_args": "file", "rt_clock": "clock", "rt_clock_put": "clock", "rt_int_of_date": "clock", "rt_random": "clock", "rt_iszero": "num",
	"rt_edit": "edit",
}

type Unit struct {
	Info *semantic.Info
}

type gen struct {
	units     []*Unit
	cur       int
	pfx       string
	images    []string
	filesData []string
	fcbs      []string
	names     map[string]int
	info      *semantic.Info
	text      strings.Builder
	data      strings.Builder
	n         int
	lits      map[string]string
	nums      map[string]string
	need      map[string]bool
	tmp       int
	maxTmp    int
	errs      []string

	tz        int
	alnumDest *semantic.Symbol
	inArith   bool
	curLabel  int
	loops     []loopCtx
}

type loopCtx struct{ done, cycle string }

func Generate(units []*Unit, tzOffset int) (string, error) {
	g := &gen{
		units: units,
		names: map[string]int{},
		tz:    tzOffset,
		lits:  map[string]string{},
		nums:  map[string]string{},
		need:  map[string]bool{"core": true},
	}
	for i, u := range units {
		if id := u.Info.Program.Identification; id != nil {
			g.names[strings.ToUpper(id.ProgramID)] = i
		}
	}
	g.program()
	if len(g.errs) > 0 {
		return "", errors.New(strings.Join(g.errs, "\n"))
	}
	return g.assemble(), nil
}

func (g *gen) errf(pos ast.Pos, format string, args ...any) {
	g.errs = append(g.errs, fmt.Sprintf("[E] linha %d, col %d: %s", pos.Line, pos.Col, fmt.Sprintf(format, args...)))
}

func (g *gen) ins(format string, args ...any) {
	g.text.WriteString("\t")
	fmt.Fprintf(&g.text, format, args...)
	g.text.WriteString("\n")
}

func (g *gen) label(l string) {
	g.text.WriteString(l + ":\n")
}

func (g *gen) newLabel(prefix string) string {
	g.n++
	return fmt.Sprintf("%s%d", prefix, g.n)
}

func (g *gen) call(name string) {
	grp := routineGroup[name]
	if grp == "" {
		grp = "core"
	}
	g.need[grp] = true
	if grp == "edit" {
		g.need["num"] = true
	}
	g.ins("jal %s", name)
}

func (g *gen) stmtLabelP(idx int) string { return fmt.Sprintf("%sP%d", g.pfx, idx) }
func (g *gen) stmtLabelE(idx int) string { return fmt.Sprintf("%sE%d", g.pfx, idx) }
func (g *gen) stmtLabelX(idx int) string { return fmt.Sprintf("%sX%d", g.pfx, idx) }

func unitPrefix(u int) string {
	if u == 0 {
		return ""
	}
	return fmt.Sprintf("U%d_", u)
}

func (g *gen) beginUnit(u int) {
	g.cur = u
	g.info = g.units[u].Info
	g.pfx = unitPrefix(u)
	g.curLabel = 0
	g.loops = nil
}

func (g *gen) dataLabel() string       { return g.pfx + "DATA" }
func (g *gen) unitData(u int) string   { return unitPrefix(u) + "DATA" }
func (g *gen) unitEntry(u int) string  { return unitPrefix(u) + "ENTRY" }
func (g *gen) unitReturn(u int) string { return unitPrefix(u) + "RET" }

func (g *gen) program() {
	g.label("main")
	if g.anyFiles() {
		g.call("rt_args")
	}
	for u := range g.units {
		g.beginUnit(u)
		g.ins("la $s0, %s", g.dataLabel())
		g.fileInit()
	}
	g.beginUnit(0)
	g.ins("la $s0, %s", g.dataLabel())
	g.unitBody()
	g.stopRun()
	g.saveUnitData()
	for u := 1; u < len(g.units); u++ {
		g.beginUnit(u)
		g.label(g.unitEntry(u))
		g.ins("addiu $sp, $sp, -20")
		g.ins("sw $ra, 0($sp)")
		g.ins("sw $s0, 4($sp)")
		g.ins("lw $t0, RT_PSP")
		g.ins("sw $t0, 8($sp)")
		g.ins("sw $fp, 12($sp)")
		g.ins("move $fp, $sp")
		g.ins("la $s0, %s", g.dataLabel())
		g.unitBody()
		g.label(g.unitReturn(u))
		g.ins("move $sp, $fp")
		g.ins("lw $t0, 8($sp)")
		g.ins("sw $t0, RT_PSP")
		g.ins("lw $fp, 12($sp)")
		g.ins("lw $s0, 4($sp)")
		g.ins("lw $ra, 0($sp)")
		g.ins("addiu $sp, $sp, 20")
		g.ins("jr $ra")
		g.saveUnitData()
	}
}

func (g *gen) saveUnitData() {
	g.images = append(g.images, g.dataImage())
	files, labels := g.fileData()
	g.filesData = append(g.filesData, files)
	g.fcbs = append(g.fcbs, labels...)
}

func (g *gen) unitBody() {
	for idx, l := range g.info.Labels {
		g.label(g.stmtLabelP(idx))
		g.curLabel = idx
		g.stmts(l.Body)
		g.label(g.stmtLabelX(idx))
		if g.info.SectionEnd(idx) == idx && l.Name != "" {
			g.endCheck(idx)
		}
	}
}

func (g *gen) goback() {
	if g.cur == 0 {
		g.stopRun()
		return
	}
	g.ins("j %s", g.unitReturn(g.cur))
}

func (g *gen) exitProgram() {
	if g.cur != 0 {
		g.ins("j %s", g.unitReturn(g.cur))
	}
}

func (g *gen) anyFiles() bool {
	for _, u := range g.units {
		for _, fi := range u.Info.Files {
			if fi.Select != nil && fi.FD != nil {
				return true
			}
		}
	}
	return false
}

func (g *gen) stopRun() {
	if g.anyFiles() {
		g.call("rt_f_closeall")
	}
	if g.info.UsesReturn && g.info.ReturnCode != nil {
		g.addrReg("$a0", g.info.ReturnCode.Addr())
		g.ins("li $a1, 9")
		g.call("rt_get_int")
		g.ins("move $a0, $v0")
		g.ins("li $v0, 17")
		g.ins("syscall")
		return
	}
	g.ins("li $v0, 10")
	g.ins("syscall")
}

func (g *gen) hasFiles() bool {
	for _, fi := range g.info.Files {
		if fi.Select != nil && fi.FD != nil {
			return true
		}
	}
	return false
}

func (g *gen) endCheck(idx int) {
	skip := g.newLabel("K")
	e := g.stmtLabelE(idx)
	g.label(e)
	g.ins("lw $t2, RT_PSP")
	g.ins("beqz $t2, %s", skip)
	g.ins("la $t3, RT_PSTK")
	g.ins("addu $t3, $t3, $t2")
	g.ins("lw $t4, -4($t3)")
	g.ins("la $t5, %s", e)
	g.ins("bne $t4, $t5, %s", skip)
	g.ins("lw $t4, -8($t3)")
	g.ins("addiu $t2, $t2, -8")
	g.ins("sw $t2, RT_PSP")
	g.ins("jr $t4")
	g.label(skip)
}

func (g *gen) assemble() string {
	var b strings.Builder
	b.WriteString("# gerado por cobolc\n\t.data\n\t.align 2\n")
	for _, img := range g.images {
		b.WriteString(img)
	}
	b.WriteString(g.data.String())
	b.WriteString("\t.align 2\n")
	for i := 0; i < g.maxTmp; i++ {
		fmt.Fprintf(&b, "TN%d:\t.space 44\n", i)
	}
	for _, f := range g.filesData {
		b.WriteString(f)
	}
	fmt.Fprintf(&b, "\t.align 2\nFCBTAB:\t.word %s0\n", strings.Join(g.fcbs, ", ")+commaIf(len(g.fcbs) > 0))
	if g.need["clock"] {
		fmt.Fprintf(&b, "\t.align 2\nRT_TZ:\t.word %d\n", g.tz)
	}
	b.WriteString("\n\t.text\n\t.globl main\n")
	b.WriteString(g.text.String())
	b.WriteString("\n")
	need := g.need
	if need["edit"] {
		need["num"] = true
	}
	if need["file"] {
		need["num"] = true
		need["str"] = true
	}
	if need["clock"] {
		need["num"] = true
	}
	b.WriteString(runtimeText(need))
	return b.String()
}

func (g *gen) bytesLabel(prefix string, data []byte) string {
	key := prefix + string(data)
	if l, ok := g.lits[key]; ok {
		return l
	}
	l := g.newLabel(prefix)
	g.lits[key] = l
	g.data.WriteString(l + ":\t")
	if len(data) == 0 {
		g.data.WriteString(".space 1\n")
		return l
	}
	g.data.WriteString(".byte ")
	for i, c := range data {
		if i > 0 {
			g.data.WriteString(",")
		}
		fmt.Fprintf(&g.data, "%d", int8(c))
	}
	g.data.WriteString("\n")
	return l
}

func (g *gen) strLabel(s string) string {
	return g.bytesLabel("S", []byte(s))
}

func (g *gen) newTmp() string {
	l := fmt.Sprintf("TN%d", g.tmp)
	g.tmp++
	if g.tmp > g.maxTmp {
		g.maxTmp = g.tmp
	}
	return l
}

func (g *gen) addrReg(reg string, off int) {
	if off < 32000 {
		g.ins("addiu %s, $s0, %d", reg, off)
		return
	}
	g.ins("li %s, %d", reg, off)
	g.ins("addu %s, %s, $s0", reg, reg)
}
