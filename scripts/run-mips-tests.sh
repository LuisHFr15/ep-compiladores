#!/usr/bin/env bash
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mars="$root/tools/mars/Mars4_5.jar"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

cd "$root"
go build -o "$tmp/cobolc" ./cmd/cobolc || exit 1
mkdir -p outputs

only="${1:-}"
total=0
passed=0

while read -r name opts; do
	[ -z "$name" ] && continue
	[ -n "$only" ] && [ "$only" != "$name" ] && continue
	total=$((total + 1))
	src="$(ls tests/input_programs/"$name".cob tests/input_programs/"$name".cbl tests/feature_programs/"$name".cob 2>/dev/null | head -1)"
	asm="outputs/$name.asm"

	if ! "$tmp/cobolc" -asm "$asm" "$src" > "$tmp/$name.compile" 2>&1; then
		echo "[FALHA] $name: erro de compilacao"
		grep -E '^\[E\]|^erro' "$tmp/$name.compile" | head -5
		continue
	fi

	work="$tmp/work_$name"
	mkdir -p "$work"
	[ -d "tests/data/$name" ] && cp -R "tests/data/$name/." "$work/"
	(cd "$work" && ls -A) > "$tmp/$name.before"

	ok=1
	for suffix in "" 2; do
		in=/dev/null
		[ -f "tests/stdin/$name.in$suffix" ] && in="$root/tests/stdin/$name.in$suffix"
		[ -n "$suffix" ] && [ "$in" = /dev/null ] && continue
		(cd "$work" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/$asm" < "$in" > "$tmp/$name.out$suffix" 2> "$tmp/$name.err$suffix")
		if ! cmp -s "$tmp/$name.out$suffix" "tests/expected/$name.out$suffix"; then
			ok=0
			echo "[FALHA] $name: saida$suffix difere"
			diff <(cat -v "tests/expected/$name.out$suffix") <(cat -v "$tmp/$name.out$suffix") | head -8
			head -3 "$tmp/$name.err$suffix"
		fi
	done

	if [ "$opts" != "nofiles" ] && [ -d "tests/expected/$name.files" ]; then
		for f in "tests/expected/$name.files"/*; do
			if ! cmp -s "$f" "$work/$(basename "$f")"; then
				ok=0
				echo "[FALHA] $name: arquivo $(basename "$f") difere"
			fi
		done
	fi

	if [ "$ok" -eq 1 ]; then
		passed=$((passed + 1))
		echo "[OK] $name"
	fi
done < tests/programs.txt

while read -r scenario name _; do
	[ -z "$scenario" ] && continue
	[ -n "$only" ] && [ "$only" != "$scenario" ] && continue
	total=$((total + 1))
	src="$(ls tests/input_programs/"$name".cob tests/input_programs/"$name".cbl tests/feature_programs/"$name".cob 2>/dev/null | head -1)"
	asm="outputs/$scenario.asm"
	if ! "$tmp/cobolc" -asm "$asm" "$src" > "$tmp/$scenario.compile" 2>&1; then
		echo "[FALHA] $scenario: erro de compilacao"
		continue
	fi
	work="$tmp/work_$scenario"
	mkdir -p "$work"
	[ -d "tests/data/$scenario" ] && cp -R "tests/data/$scenario/." "$work/"
	in=/dev/null
	[ -f "tests/stdin/$scenario.in" ] && in="$root/tests/stdin/$scenario.in"
	(cd "$work" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/$asm" < "$in" > "$tmp/$scenario.out" 2> "$tmp/$scenario.err")
	code=$?
	if cmp -s "$tmp/$scenario.out" "tests/expected/$scenario.out" && [ "$code" = "$(cat "tests/expected/$scenario.code")" ]; then
		passed=$((passed + 1))
		echo "[OK] $scenario (aborta com saida $code)"
	else
		echo "[FALHA] $scenario: saida ou codigo ($code) diferem"
		diff <(cat -v "tests/expected/$scenario.out") <(cat -v "$tmp/$scenario.out") | head -8
	fi
done < tests/runtime_errors.txt

if [ -z "$only" ] || [ "$only" = BUSCA01A ]; then
	total=$((total + 1))
	mkdir -p "$tmp/vazio" "$tmp/arq_unico"
	cp tests/data/BUSCA01A/CADASTRO2.dat "$tmp/arq_unico/clientes.dat"
	(cd "$tmp/vazio" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/outputs/BUSCA01A.asm" pa "$tmp/arq_unico/clientes.dat" < "$root/tests/stdin/BUSCA01A.in" > "$tmp/BUSCA01A.pa_arq" 2> /dev/null)
	if cmp -s "$tmp/BUSCA01A.pa_arq" tests/expected/BUSCA01A.out; then
		passed=$((passed + 1))
		echo "[OK] BUSCA01A (pa com o caminho do arquivo, com outro nome)"
	else
		echo "[FALHA] BUSCA01A com pa apontando para o arquivo: saida difere"
	fi
fi

for name in BUSCA01A CAD0005A; do
	[ -n "$only" ] && [ "$only" != "$name" ] && continue
	total=$((total + 1))
	asm="outputs/$name.asm"
	work="$tmp/work_pa_$name"
	mkdir -p "$work" "$tmp/vazio"
	[ -d "tests/data/$name" ] && cp -R "tests/data/$name/." "$work/"
	ok=1
	for suffix in "" 2; do
		in=/dev/null
		[ -f "tests/stdin/$name.in$suffix" ] && in="$root/tests/stdin/$name.in$suffix"
		[ -n "$suffix" ] && [ "$in" = /dev/null ] && continue
		(cd "$tmp/vazio" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/$asm" pa "$work" < "$in" > "$tmp/$name.pa$suffix" 2> /dev/null)
		if ! cmp -s "$tmp/$name.pa$suffix" "tests/expected/$name.out$suffix"; then
			ok=0
			echo "[FALHA] $name com pasta de dados (pa): saida$suffix difere"
		fi
	done
	if [ "$ok" -eq 1 ]; then
		passed=$((passed + 1))
		echo "[OK] $name (pasta de dados por pa, rodando de outra pasta)"
	fi
done

for modo in igual renomeado; do
	[ -n "$only" ] && [ "$only" != CAD0005A ] && continue
	total=$((total + 1))
	work="$tmp/work_arq_$modo"
	mkdir -p "$work" "$tmp/vazio"
	arq="$work/CADAGENDA.dat"
	[ "$modo" = renomeado ] && arq="$work/agenda_renomeada.dat"
	cp tests/data/CAD0005A/CADAGENDA.dat "$arq"
	ok=1
	for suffix in "" 2; do
		in=/dev/null
		[ -f "tests/stdin/CAD0005A.in$suffix" ] && in="$root/tests/stdin/CAD0005A.in$suffix"
		[ -n "$suffix" ] && [ "$in" = /dev/null ] && continue
		(cd "$tmp/vazio" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/outputs/CAD0005A.asm" pa "$arq" < "$in" > "$tmp/CAD0005A.arq$suffix" 2> /dev/null)
		if ! cmp -s "$tmp/CAD0005A.arq$suffix" "tests/expected/CAD0005A.out$suffix"; then
			ok=0
			echo "[FALHA] CAD0005A gravando no arquivo passado ($modo): saida$suffix difere"
		fi
	done
	if [ "$(ls -A "$work" | wc -l | tr -d ' ')" != 1 ]; then
		ok=0
		echo "[FALHA] CAD0005A ($modo): apareceu arquivo alem do passado: $(ls -A "$work" | tr '\n' ' ')"
	fi
	if [ "$ok" -eq 1 ]; then
		passed=$((passed + 1))
		echo "[OK] CAD0005A (pa com o arquivo, nome $modo: le e regrava o proprio arquivo)"
	fi
done

if [ -z "$only" ] || [ "$only" = CAD0004A ]; then
	total=$((total + 1))
	work="$tmp/work_arq_CAD0004A"
	mkdir -p "$work" "$tmp/vazio"
	(cd "$tmp/vazio" && perl -e 'alarm shift; exec @ARGV' 120 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$root/outputs/CAD0004A.asm" pa "$work/CADASTRO.dat" < "$root/tests/stdin/CAD0004A.in" > "$tmp/CAD0004A.arq" 2> /dev/null)
	if cmp -s "$tmp/CAD0004A.arq" tests/expected/CAD0004A.out && cmp -s "$work/CADASTRO.dat" tests/expected/CAD0004A.files/CADASTRO.dat && [ "$(ls -A "$work" | wc -l | tr -d ' ')" = 1 ]; then
		passed=$((passed + 1))
		echo "[OK] CAD0004A (pa com o caminho do arquivo a criar: grava nele)"
	else
		echo "[FALHA] CAD0004A com pa apontando para o arquivo a criar: saida ou arquivo difere"
	fi
fi

echo
echo "Resumo: $passed/$total programas com saida identica ao GnuCOBOL"
[ "$passed" -eq "$total" ]
