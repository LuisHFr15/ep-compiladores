#!/usr/bin/env bash
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dir="${FONTES_DIR:-$root/inputs/codigo_fonte_cobol}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

cd "$root"
go build -o "$tmp/cobolc" ./cmd/cobolc || exit 1

ok=0
fail=0
falhas_alvo=0
: > "$tmp/erros.txt"

for f in "$dir"/*.cbl "$dir"/*.cob; do
	[ -f "$f" ] || continue
	n="$(basename "$f")"
	base="${n%.*}"
	alvo=0
	grep -qx "$base" tests/fontes_alvo.txt 2>/dev/null && alvo=1
	if "$tmp/cobolc" -I "$dir" -asm "$tmp/$base.asm" "$f" > "$tmp/$base.log" 2>&1; then
		ok=$((ok + 1))
		printf '%-6s %s\n' "OK" "$n"
	else
		fail=$((fail + 1))
		motivo="$(grep -m1 -E '^\[E\]|^erro:' "$tmp/$base.log" | sed -E 's/^erro: //' | cut -c1-90)"
		if [ "$alvo" -eq 1 ]; then
			falhas_alvo=$((falhas_alvo + 1))
			printf '%-6s %s  %s\n' "FALHA" "$n" "$motivo"
		else
			fora="$(grep -E "^$base " tests/fontes_fora_de_escopo.txt 2>/dev/null | cut -d' ' -f2- | head -1)"
			if [ -n "$fora" ]; then
				printf '%-6s %s  [fora de escopo: %s]\n' "falha" "$n" "$fora"
			else
				printf '%-6s %s  [pendente]\n' "falha" "$n"
			fi
		fi
		grep -E '^\[E\]|^erro:' "$tmp/$base.log" | sed -E 's/^erro: //; s/linha [0-9]+, col [0-9]+: //' >> "$tmp/erros.txt"
	fi
done

echo
echo "Compilam: $ok   Nao compilam: $fail   Falhas em programas-alvo: $falhas_alvo"
if [ "${1:-}" = "-v" ] && [ -s "$tmp/erros.txt" ]; then
	echo
	echo "Mensagens mais comuns:"
	sed -E "s/'[^']*'/'X'/g; s/\"[^\"]*\"/\"X\"/g; s/[0-9]+/N/g" "$tmp/erros.txt" | sort | uniq -c | sort -rn | head -25
fi
[ "$falhas_alvo" -eq 0 ]
