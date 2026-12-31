#!/usr/bin/env bash
# Baixa rojo, luau e luau-lsp para ferramentas/bin e instala o que os scripts em Python usam.
# Linux, WSL ou Windows (no Git Bash). Uso: bash ferramentas/instalar.sh
set -euo pipefail
cd "$(dirname "$0")"; mkdir -p bin; cd bin
case "$(uname -s)" in
	MINGW*|MSYS*) R=windows-x86_64; L=windows; P=win64; PY=python ;;
	*) R=linux-x86_64; L=ubuntu; P=linux-x86_64; PY=python3 ;;
esac
pega() { curl -fsSL "$1" -o pacote.zip && unzip -qo pacote.zip && rm pacote.zip; }
[ -x rojo ] || pega https://github.com/rojo-rbx/rojo/releases/download/v7.5.1/rojo-7.5.1-$R.zip
[ -x luau ] || pega https://github.com/luau-lang/luau/releases/latest/download/luau-$L.zip
[ -x luau-lsp ] || pega https://github.com/JohnnyMorganz/luau-lsp/releases/download/1.71.0/luau-lsp-$P.zip
[ -s globalTypes.d.luau ] || curl -fsSL https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.71.0/scripts/globalTypes.d.luau -o globalTypes.d.luau
chmod +x rojo* luau*
$PY -m pip install -q numpy scipy numba pillow scikit-image fast-simplification imageio imageio-ffmpeg 2>/dev/null || $PY -m pip install -q --break-system-packages numpy scipy numba pillow scikit-image fast-simplification imageio imageio-ffmpeg
echo "Pronto. Agora: bash ferramentas/testar.sh"
