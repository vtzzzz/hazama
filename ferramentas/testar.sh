#!/usr/bin/env bash
# Confere tipos, compila tudo e roda os testes das regras. Uso: bash ferramentas/testar.sh
cd "$(dirname "$0")/.."; T="$PWD/ferramentas/bin"; X=$(mktemp -d); falhou=0
PY=python3; case "$(uname -s)" in MINGW*|MSYS*) PY=python; export PYTHONUTF8=1 ;; esac
"$T/rojo" sourcemap --include-non-scripts default.project.json -o sourcemap.json >/dev/null
echo "== tipos"; S=$("$T/luau-lsp" analyze --definitions="$T/globalTypes.d.luau" --sourcemap=sourcemap.json src/shared src/server src/client src/personagem 2>&1 | grep -v "INFO\|WARN"); "$T/rojo" sourcemap --include-non-scripts regioes.project.json -o sourcemap.json >/dev/null; S="$S$("$T/luau-lsp" analyze --definitions="$T/globalTypes.d.luau" --sourcemap=sourcemap.json src/regioes/*.luau 2>&1 | grep -v "INFO\|WARN")"; rm -f sourcemap.json
if [ -n "$S" ]; then echo "$S"; falhou=1; fi
echo "== compilar"; while read -r f; do "$T/luau-compile" --null "$f" >/dev/null || { echo "FALHOU $f"; falhou=1; }; done < <(find src -name '*.luau')
for t in combate fogo trovao gelo chefe despertar maestria; do
	echo "== $t"
	if $PY "ferramentas/testes/$t.py" "$X/$t.luau" && "$T/luau" "$X/$t.luau" > "$X/$t.txt" 2>&1; then tail -2 "$X/$t.txt"; else tail -15 "$X/$t.txt"; falhou=1; fi
done
echo "== efeitos avisados pelo servidor e sem desenho, ou o contrario (esperado: BolaBate, BolaVoa, Esquiva)"
grep -oh 'FireAllClients("[A-Za-z]*\|efeito("[A-Za-z]*' src/server/*.luau | grep -o '"[A-Za-z]*' | tr -d '"' | sort -u > "$X/a"
grep -oh "^function E\.[A-Za-z]*" src/client/*.luau | sed 's/.*\.//' | sort -u > "$X/b"; comm -3 "$X/a" "$X/b"
rm -rf "$X"; [ $falhou = 0 ] && echo "TUDO CERTO" || { echo "TEM ERRO"; exit 1; }
