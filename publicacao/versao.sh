#!/usr/bin/env bash
# Escreve o número da próxima versão, a partir da última tag e dos commits desde ela.
# Não escreve nada quando o commit atual já saiu em uma versão.
#   "!" antes dos dois-pontos: 1.2.3 vira 2.0.0. Antes da 1.0.0, 0.2.3 vira 0.3.0.
#   feat: 1.2.3 vira 1.3.0
#   qualquer outro: 1.2.3 vira 1.2.4
# A 1.0.0 é uma decisão de gente: crie a tag v1.0.0 à mão.
set -euo pipefail

ultima=$(git for-each-ref --count=1 --sort=-version:refname --format='%(refname:short)' 'refs/tags/v*')
if [[ -z $ultima ]]; then
	echo "0.1.0"
	exit
fi
if ! [[ $ultima =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
	echo "A última tag, $ultima, não está no formato v1.2.3." >&2
	exit 1
fi
maior=${BASH_REMATCH[1]} meio=${BASH_REMATCH[2]} menor=${BASH_REMATCH[3]}
if git merge-base --is-ancestor HEAD "$ultima"; then
	exit
fi

assuntos=$(git log --format=%s "$ultima..HEAD")
incompativel='^[a-z]+(\([^)]+\))?!: '
funcionalidade='^feat(\([^)]+\))?: '
if ((maior > 0)) && grep -qE "$incompativel" <<<"$assuntos"; then
	echo "$((maior + 1)).0.0"
elif grep -qE "$incompativel|$funcionalidade" <<<"$assuntos"; then
	echo "$maior.$((meio + 1)).0"
else
	echo "$maior.$meio.$((menor + 1))"
fi
