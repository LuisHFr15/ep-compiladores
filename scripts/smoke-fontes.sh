#!/usr/bin/env bash
# Executa cada fonte-alvo no GnuCOBOL e no MARS (mesma entrada, pasta de trabalho propria) e compara
# saida e codigo de saida. Uso: smoke-fontes.sh [-v] [programa...]
# Entradas: tests/stdin/<programa>.in ou tests/smoke/<programa>.in; arquivos de partida em tests/data/<programa>/ ou tests/smoke/<programa>.data/
set -u

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
dir="$root/inputs/codigo_fonte_cobol"
mars="$root/tools/mars/Mars4_5.jar"

srcof() {
	for ext in cbl cob; do
		[ -f "$dir/$1.$ext" ] && { echo "$dir/$1.$ext"; return 0; }
	done
	return 1
}

mask() {
	sed -E 's#[0-9]{2}/[0-9]{2}/[0-9]{4}#DD/MM/AAAA#g; s#[0-9]{2}:[0-9]{2}(:[0-9]{2})?#HH:MM#g; s#[0-9]{4}-[0-9]{2}-[0-9]{2}#AAAA-MM-DD#g; s#(HORA: )[0-9]{8}#\1HHMMSSCC#g'
}

deps() {
	local seen=" $1 " queue="$1" cur f c
	while [ -n "$queue" ]; do
		cur="${queue%% *}"
		queue="${queue#"$cur"}"
		queue="${queue# }"
		f="$(srcof "$cur")" || continue
		for c in $(grep -ohiE "CALL +['\"][A-Za-z0-9_-]+['\"]" "$f" | sed -E "s/.*['\"]([^'\"]+)['\"]/\1/" | tr a-z A-Z | sort -u); do
			case "$seen" in *" $c "*) continue ;; esac
			if srcof "$c" > /dev/null; then
				seen="$seen$c "
				queue="$queue $c"
			fi
		done
	done
	echo "$seen"
}

run_one() {
	local name="$1" tmp="$2" verbose="$3"
	local src srcs in
	src="$(srcof "$name")" || { echo "[ERRO] $name: fonte nao encontrado"; return; }
	srcs=""
	for d in $(deps "$name"); do srcs="$srcs $(srcof "$d")"; done

	in=/dev/null
	[ -f "$root/tests/stdin/$name.in" ] && in="$root/tests/stdin/$name.in"
	[ -f "$root/tests/smoke/$name.in" ] && in="$root/tests/smoke/$name.in"
	for side in ref mars; do
		mkdir -p "$tmp/$name.$side"
		[ -d "$root/tests/data/$name" ] && cp -R "$root/tests/data/$name/." "$tmp/$name.$side/"
		[ -d "$root/tests/smoke/$name.data" ] && cp -R "$root/tests/smoke/$name.data/." "$tmp/$name.$side/"
	done

	if ! cobc -x -I "$dir" -o "$tmp/$name.bin" $srcs 2> "$tmp/$name.cobc.log"; then
		echo "[SEM-REF] $name: o cobc nao compila"
		return
	fi
	if ! "$tmp/cobolc" -I "$dir" -asm "$tmp/$name.asm" "$src" > "$tmp/$name.cc.log" 2>&1; then
		echo "[NAO-COMPILA] $name: $(grep -m1 -E '^\[E\]' "$tmp/$name.cc.log" | cut -c1-100)"
		return
	fi

	(cd "$tmp/$name.ref" && perl -e 'alarm shift; exec @ARGV' 20 "$tmp/$name.bin" < "$in" > "$tmp/$name.ref.out" 2> "$tmp/$name.ref.err"; echo $? > "$tmp/$name.ref.code")
	(cd "$tmp/$name.mars" && perl -e 'alarm shift; exec @ARGV' 90 java -Dfile.encoding=ISO-8859-1 -Dstdout.encoding=ISO-8859-1 -jar "$mars" nc me sm "$tmp/$name.asm" < "$in" > "$tmp/$name.mars.out" 2> "$tmp/$name.mars.err"; echo $? > "$tmp/$name.mars.code")

	local rc mc
	rc="$(cat "$tmp/$name.ref.code")"
	mc="$(cat "$tmp/$name.mars.code")"
	grep -v 'implicit CLOSE' "$tmp/$name.ref.err" | cat "$tmp/$name.ref.out" - | mask > "$tmp/$name.ref.all"
	mask < "$tmp/$name.mars.out" > "$tmp/$name.mars.all"

	local arqs=""
	for f in $(cd "$tmp/$name.ref" && ls -A); do
		if [ -f "$tmp/$name.mars/$f" ]; then
			mask < "$tmp/$name.ref/$f" > "$tmp/$name.ref.f" 2> /dev/null
			mask < "$tmp/$name.mars/$f" > "$tmp/$name.mars.f" 2> /dev/null
			cmp -s "$tmp/$name.ref.f" "$tmp/$name.mars.f" || arqs="$arqs $f"
		else
			arqs="$arqs $f(ausente)"
		fi
	done

	if grep -vE 'readString' "$tmp/$name.mars.err" 2> /dev/null | grep -qE 'Exception|Error in'; then
		echo "[CRASH-MARS] $name: $(grep -m1 -E 'Exception|Error in' "$tmp/$name.mars.err" | cut -c1-100)"
	elif [ "$mc" = 142 ]; then
		echo "[TRAVOU] $name: o MARS passou do limite de tempo (cobc: saida $rc)"
	elif [ "$rc" = 142 ]; then
		echo "[REF-TRAVA] $name: o cobc tambem nao termina com esta entrada"
	elif cmp -s "$tmp/$name.ref.all" "$tmp/$name.mars.all" && [ "$rc" = "$mc" ] && [ -z "$arqs" ]; then
		echo "[OK] $name (saida $rc)"
	elif cmp -s "$tmp/$name.ref.all" "$tmp/$name.mars.all" && [ "$rc" = "$mc" ]; then
		echo "[DIFERE] $name (saida igual; arquivos diferentes:$arqs)"
	else
		echo "[DIFERE] $name (cobc $rc, mars $mc)"
		[ "$verbose" = 1 ] && diff "$tmp/$name.ref.all" "$tmp/$name.mars.all" | head -8
	fi
}

if [ "${1:-}" = "--one" ]; then
	run_one "$2" "$3" "$4"
	exit 0
fi

verbose=0
[ "${1:-}" = "-v" ] && { verbose=1; shift; }

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cd "$root"
go build -o "$tmp/cobolc" ./cmd/cobolc || exit 1

if [ $# -gt 0 ]; then
	names="$*"
else
	names="$(cat tests/fontes_alvo.txt)"
fi

res="$tmp/resultado.txt"
export -f run_one srcof mask deps
export root dir mars
printf '%s\n' $names | xargs -P 4 -I{} bash "$0" --one {} "$tmp" "$verbose" | tee "$res"

echo
for k in OK DIFERE TRAVOU CRASH-MARS REF-TRAVA NAO-COMPILA SEM-REF; do
	printf '%s: %s   ' "$k" "$(grep -c "^\[$k\]" "$res")"
done
echo
[ "$(grep -cE '^\[(DIFERE|TRAVOU|NAO-COMPILA|CRASH-MARS)\]' "$res")" -eq 0 ]
