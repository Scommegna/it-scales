#!/usr/bin/env bash
# Monta o jogo para Linux, Windows e Mac, sem mexer na pasta do projeto.
# Uso: publicacao/montar.sh 0.1.0 pasta-de-saida
# Precisa do Godot com os modelos de exportação, do mksquashfs, do curl e do unzip.
set -euo pipefail

versao=$1
mkdir -p "$2"
saida=$(realpath "$2")
raiz=$(realpath "$(dirname "$0")/..")

# Ao trocar a versão, troque também o SHA-256, que aparece na página dela no GitHub.
RUNTIME_VERSAO=20251108
RUNTIME_SHA256=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d

temporaria=$(mktemp -d)
trap 'rm -rf "$temporaria"' EXIT
projeto=$temporaria/projeto
appdir=$temporaria/AppDir

# O Godot pode sair com código 0 mesmo depois de um erro, então a saída também é conferida.
rodar_sem_erros() {
	local registro=$temporaria/registro.txt
	"$@" 2>&1 | tee "$registro"
	if grep -qE '(^|[[:space:]])(SCRIPT |USER )?ERROR:' "$registro"; then
		echo "Falhou: $*" >&2
		return 1
	fi
}

copiar_projeto() {
	mkdir "$projeto"
	git -C "$raiz" ls-files -z --cached --others --exclude-standard |
		(cd "$raiz" && xargs -0 cp --parents -t "$projeto")
	sed -i "s/^config\/name=.*/&\nconfig\/version=\"$versao\"/" "$projeto/project.godot"
	grep -q "^config/version=\"$versao\"$" "$projeto/project.godot"
	godot --headless --path "$projeto" --import
}

exportar() {
	rodar_sem_erros godot --headless --path "$projeto" --export-release "$1" "$2"
	test -s "$2"
}

montar_appimage() {
	install -Dm755 "$temporaria/it-scales" "$appdir/usr/bin/it-scales"
	cp "$raiz/publicacao/it-scales.desktop" "$appdir/"
	cp "$raiz/icone.svg" "$appdir/it-scales.svg"
	ln -s it-scales.svg "$appdir/.DirIcon"
	ln -s usr/bin/it-scales "$appdir/AppRun"

	local runtime=$temporaria/runtime
	curl -fsSL --retry 3 -o "$runtime" \
		"https://github.com/AppImage/type2-runtime/releases/download/$RUNTIME_VERSAO/runtime-x86_64"
	echo "$RUNTIME_SHA256  $runtime" | sha256sum --check
	mksquashfs "$appdir" "$temporaria/conteudo" -root-owned -noappend -comp zstd -quiet -no-progress
	# Um AppImage é o programa que abre o pacote seguido do próprio pacote.
	cat "$runtime" "$temporaria/conteudo" >"$saida/It-Scales-Linux.AppImage"
	chmod +x "$saida/It-Scales-Linux.AppImage"
}

# Abre o AppImage por alguns quadros, com um save só dele, para uma peça esquecida aparecer aqui.
conferir_appimage() {
	APPIMAGE_EXTRACT_AND_RUN=1 XDG_DATA_HOME=$temporaria/dados rodar_sem_erros \
		timeout 60 "$saida/It-Scales-Linux.AppImage" --headless --quit-after 60
}

copiar_projeto
exportar Linux "$temporaria/it-scales"
exportar Windows "$saida/It-Scales-Windows.exe"
exportar macOS "$saida/It-Scales-macOS.zip"
montar_appimage
conferir_appimage
rodar_sem_erros godot --headless --path "$projeto" --script res://publicacao/licencas.gd -- "$saida/LICENCAS.txt"
ls -lh "$saida"
