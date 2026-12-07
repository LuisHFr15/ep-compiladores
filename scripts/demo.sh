#!/usr/bin/env bash
# Compila um fonte de inputs/codigo_fonte_cobol (o .asm vai para outputs/) e executa no MARS.
# Uso: demo.sh [-i] [-d pasta-de-dados] <PROGRAMA>
#   sem -d: copia os arquivos de partida de tests/smoke/<PROGRAMA>.data/ (e tests/data/<PROGRAMA>/)
#           para /tmp/demo/<PROGRAMA> e usa essa pasta como pasta de dados
#   com -d: usa a sua pasta de dados, ou o seu arquivo de dados (o que o programa criar ou alterar fica ali, nao numa copia)
#   sem -i: usa a entrada de tests/smoke/<PROGRAMA>.in (ou tests/stdin/<PROGRAMA>.in)
#   com -i: le do teclado
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
interativo=0
dados=""
while [ $# -gt 0 ]; do
	case "$1" in
	-i) interativo=1; shift ;;
	-d) dados="${2:?uso: demo.sh [-i] [-d pasta-de-dados] <PROGRAMA>}"; shift 2 ;;
	*) break ;;
	esac
done
nome="${1:?uso: demo.sh [-i] [-d pasta-de-dados] <PROGRAMA>}"

if [ -n "$dados" ]; then
	if [ -f "$dados" ]; then
		dados="$(cd "$(dirname "$dados")" && pwd)/$(basename "$dados")"
	else
		mkdir -p "$dados"
		dados="$(cd "$dados" && pwd)"
	fi
fi

src=""
for ext in cbl cob; do
	[ -f "$root/inputs/codigo_fonte_cobol/$nome.$ext" ] && src="$root/inputs/codigo_fonte_cobol/$nome.$ext"
done
[ -n "$src" ] || { echo "fonte nao encontrado: $nome"; exit 1; }

cd "$root" && go build -o /tmp/cobolc-demo ./cmd/cobolc || exit 1

if [ -z "$dados" ]; then
	work="/tmp/demo/$nome"
	rm -rf "$work"
	mkdir -p "$work"
	[ -d "tests/smoke/$nome.data" ] && cp -R "tests/smoke/$nome.data/." "$work/"
	[ -d "tests/data/$nome" ] && cp -R "tests/data/$nome/." "$work/"
else
	work="$dados"
fi

asm="$root/outputs/$nome.asm"
/tmp/cobolc-demo -I "$root/inputs/codigo_fonte_cobol" -asm "$asm" "$src" | grep -E 'Resultado|Subprograma|^\[E\]'
[ -f "$asm" ] || exit 1
echo "--- .asm gerado em $asm"

in=/dev/null
[ -f "tests/stdin/$nome.in" ] && in="$root/tests/stdin/$nome.in"
[ -f "tests/smoke/$nome.in" ] && in="$root/tests/smoke/$nome.in"

echo "--- executando no MARS (pasta de dados: $work)"
mars=(java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$root/tools/mars/Mars4_5.jar" nc me sm "$asm" pa "$work")
if [ "$interativo" -eq 1 ]; then
	"${mars[@]}"
else
	"${mars[@]}" < "$in"
fi
code=$?
if [ -f "$work" ]; then
	echo "--- saida $code; arquivo de dados: $work; arquivos na mesma pasta:"
	ls -A "$(dirname "$work")"
else
	echo "--- saida $code; arquivos na pasta de dados:"
	ls -A "$work"
fi
