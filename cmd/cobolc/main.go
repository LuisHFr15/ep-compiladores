package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"time"

	"ep-compiladores/internal/codegen/mips"
	"ep-compiladores/internal/diagnostic"
	"ep-compiladores/internal/lexer"
	"ep-compiladores/internal/parser"
	"ep-compiladores/internal/preprocess"
	"ep-compiladores/internal/report"
	"ep-compiladores/internal/semantic"
	"ep-compiladores/internal/source"
)

type dirList []string

func (d *dirList) String() string     { return strings.Join(*d, ",") }
func (d *dirList) Set(v string) error { *d = append(*d, v); return nil }

type unit struct {
	path string
	exp  *preprocess.Expander
	res  *report.Result
	info *semantic.Info
}

func main() {
	output := flag.String("o", "", "arquivo .txt para salvar o relatório (tokens e erros)")
	asmOut := flag.String("asm", "", "arquivo .asm de saída; sem pasta, grava em outputs/ (padrão: outputs/<nome>.asm)")
	debug := flag.Bool("debug", false, "inclui as linhas de depuração (coluna 7 = D)")
	tokens := flag.Bool("tokens", false, "imprime o fluxo de tokens no terminal")
	var includes dirList
	flag.Var(&includes, "I", "pasta de busca de copybooks e subprogramas (pode repetir)")
	flag.Usage = func() {
		fmt.Fprintln(os.Stderr, "uso: cobolc [-debug] [-tokens] [-I dir] [-o relatorio.txt] [-asm saida.asm] <arquivo.cob>")
	}
	flag.Parse()

	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(1)
	}
	path := flag.Arg(0)

	main, err := compile(path, includes, *debug)
	if err != nil {
		fmt.Fprintln(os.Stderr, "erro:", err)
		os.Exit(1)
	}

	full := report.Render(main.res, true)
	if *tokens {
		fmt.Print(full)
	} else {
		fmt.Print(report.Render(main.res, false))
	}

	if *output != "" {
		if err := write(*output, full); err != nil {
			fmt.Fprintln(os.Stderr, "erro ao gravar saída:", err)
			os.Exit(1)
		}
	}

	if main.res.Failed() {
		os.Exit(1)
	}

	units, failed := link(main, includes, *debug)
	if failed {
		os.Exit(1)
	}

	_, tz := time.Now().Zone()
	asm, err := mips.Generate(units, tz)
	if err != nil {
		fmt.Fprintln(os.Stderr, "erro:", locateText(main.exp, err.Error()))
		os.Exit(1)
	}
	target := asmTarget(path, *asmOut)
	if err := write(target, asm); err != nil {
		fmt.Fprintln(os.Stderr, "erro ao gravar assembly:", err)
		os.Exit(1)
	}
}

func asmTarget(path, flagValue string) string {
	name := flagValue
	if name == "" {
		base := filepath.Base(path)
		name = strings.TrimSuffix(base, filepath.Ext(base)) + ".asm"
	}
	if filepath.Base(name) == name {
		return filepath.Join("outputs", name)
	}
	return name
}

func compile(path string, includes []string, debug bool) (*unit, error) {
	content, err := source.Read(path)
	if err != nil {
		return nil, err
	}
	exp := &preprocess.Expander{Dirs: append([]string{filepath.Dir(path)}, includes...)}
	text := exp.Expand(string(content))

	res := &report.Result{Path: path, Copy: exp.Diags}
	res.Stream = lexer.New(text, debug).Tokenize()
	locate := func(ds []diagnostic.Diagnostic) {
		for i := range ds {
			file, line := exp.Locate(ds[i].Line)
			if file != "" {
				ds[i].Message = "(" + file + ") " + ds[i].Message
			}
			ds[i].Line = line
		}
	}
	locate(res.Stream.Diagnostics)

	u := &unit{path: path, exp: exp, res: res}
	if len(res.Copy) == 0 && !res.Stream.HasErrors() {
		res.Program, res.Syntax = parser.New(res.Stream.Tokens).ParseProgram()
		locate(res.Syntax)
		if len(res.Syntax) == 0 {
			u.info = semantic.Analyze(res.Program)
			locate(u.info.Diags)
			res.Semantic = u.info.Diags
		}
	}
	return u, nil
}

func link(main *unit, includes []string, debug bool) ([]*mips.Unit, bool) {
	units := []*mips.Unit{{Info: main.info}}
	loaded := map[string]bool{}
	if id := main.info.Program.Identification; id != nil {
		loaded[strings.ToUpper(id.ProgramID)] = true
	}
	files := map[string]bool{filepath.Clean(main.path): true}
	dirs := append([]string{filepath.Dir(main.path)}, includes...)

	queue := append([]string(nil), main.info.Calls...)
	failed := false
	for len(queue) > 0 {
		name := strings.ToUpper(strings.TrimSpace(queue[0]))
		queue = queue[1:]
		if loaded[name] {
			continue
		}
		file := findProgram(name, dirs)
		if file == "" || files[filepath.Clean(file)] {
			continue
		}
		files[filepath.Clean(file)] = true
		u, err := compile(file, includes, debug)
		if err != nil {
			fmt.Fprintln(os.Stderr, "erro:", err)
			failed = true
			continue
		}
		if u.res.Failed() {
			fmt.Printf("\n=== Subprograma %s ===\n%s", name, report.Render(u.res, false))
			failed = true
			continue
		}
		id := name
		if p := u.info.Program.Identification; p != nil {
			id = strings.ToUpper(p.ProgramID)
		}
		if loaded[id] {
			continue
		}
		loaded[id] = true
		fmt.Printf("Subprograma ligado: %s (%s)\n", id, file)
		units = append(units, &mips.Unit{Info: u.info})
		queue = append(queue, u.info.Calls...)
	}
	return units, failed
}

func findProgram(name string, dirs []string) string {
	for _, dir := range dirs {
		for _, variant := range []string{name, strings.ToLower(name)} {
			for _, ext := range []string{".cbl", ".cob", ".CBL", ".COB"} {
				p := filepath.Join(dir, variant+ext)
				if st, err := os.Stat(p); err == nil && !st.IsDir() {
					return p
				}
			}
		}
	}
	return ""
}

var lineRef = regexp.MustCompile(`linha (\d+),`)

func locateText(exp *preprocess.Expander, msg string) string {
	return lineRef.ReplaceAllStringFunc(msg, func(m string) string {
		n, _ := strconv.Atoi(lineRef.FindStringSubmatch(m)[1])
		file, line := exp.Locate(n)
		if file != "" {
			return "linha " + strconv.Itoa(line) + " (" + file + "),"
		}
		return "linha " + strconv.Itoa(line) + ","
	})
}

func write(path, data string) error {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		return err
	}
	return os.WriteFile(path, []byte(data), 0o644)
}
