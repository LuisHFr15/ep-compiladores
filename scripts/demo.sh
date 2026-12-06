#!/usr/bin/env bash
# Compila e executa um fonte de inputs/codigo_fonte_cobol no MARS, na pasta de trabalho com os arquivos
# de partida de tests/smoke/<PROGRAMA>.data/. Uso: demo.sh [-i] <PROGRAMA> [pasta-de-trabalho]
#   sem -i: usa a entrada de tests/smoke/<PROGRAMA>.in (ou tests/stdin/<PROGRAMA>.in)
#   com -i: le do teclado
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
interativo=0
[ "${1:-}" = "-i" ] && { interativo=1; shift; }
nome="${1:?uso: demo.sh [-i] <PROGRAMA> [pasta-de-trabalho]}"
work="${2:-/tmp/demo/$nome}"

src=""
for ext in cbl cob; do
	[ -f "$root/inputs/codigo_fonte_cobol/$nome.$ext" ] && src="$root/inputs/codigo_fonte_cobol/$nome.$ext"
done
[ -n "$src" ] || { echo "fonte nao encontrado: $nome"; exit 1; }

cd "$root" && go build -o /tmp/cobolc-demo ./cmd/cobolc || exit 1
rm -rf "$work"
mkdir -p "$work"
[ -d "tests/smoke/$nome.data" ] && cp -R "tests/smoke/$nome.data/." "$work/"
[ -d "tests/data/$nome" ] && cp -R "tests/data/$nome/." "$work/"

asm="$root/outputs/$nome.asm"
/tmp/cobolc-demo -I "$root/inputs/codigo_fonte_cobol" -asm "$asm" "$src" | grep -E 'Resultado|Subprograma|^\[E\]'
[ -f "$asm" ] || exit 1
echo "--- .asm gerado em $asm"

in=/dev/null
[ -f "tests/stdin/$nome.in" ] && in="$root/tests/stdin/$nome.in"
[ -f "tests/smoke/$nome.in" ] && in="$root/tests/smoke/$nome.in"

echo "--- executando no MARS (pasta de trabalho: $work)"
cd "$work" || exit 1
mars=(java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$root/tools/mars/Mars4_5.jar" nc me sm "$asm")
if [ "$interativo" -eq 1 ]; then
	"${mars[@]}"
else
	"${mars[@]}" < "$in"
fi
echo "--- saida $?; arquivos na pasta:"
ls -A "$work"
