#!/usr/bin/env bash
# Junta as branches DDL, DML e DD na master, cada uma virando uma pasta.
# O historico de commits das branches e preservado (merge de subarvore).
#
# Uso (dentro do seu clone do SqlScripts2, com a working tree limpa):
#     bash reorganizar_repo.sh
#
# O script NAO faz push. Confira o resultado e depois rode:
#     git push origin master
#
# Resultado final na master:
#     README.md
#     DDL/  (DDL_01..09, FullScript-DDL.sql, log_alteracoes.png)
#     DML/  (DML_05..14, 21, FullScript-DML.sql)
#     DD/   (DD_01, FullScript-DD.sql)
#     Outros/ (o arquivo conexao22309389(29-09-2026).sql que estava solto na master)

set -euo pipefail
git config core.quotepath false

if [ -n "$(git status --porcelain)" ]; then
  echo "A working tree tem alteracoes nao commitadas. Faca commit ou stash antes." >&2
  exit 1
fi

git fetch --all --prune
git checkout master
git pull --ff-only origin master

# Cria um ponto de seguranca para voltar atras se algo der errado:
#   git reset --hard backup-antes-da-reorganizacao
git branch -f backup-antes-da-reorganizacao master

# ---------------------------------------------------------------
# 1) Traz cada branch para dentro de uma pasta (historico preservado)
# ---------------------------------------------------------------
for B in DDL DML DD; do
  echo ">> Mesclando branch $B em $B/"
  git merge -s ours --no-commit --no-ff "origin/$B" || true
  git read-tree --prefix="$B/" -u "origin/$B"
  git commit -q -m "Merge da branch $B na master (pasta $B/)"
done

# ---------------------------------------------------------------
# 2) Arruma a estrutura: sobe os arquivos de SCRIPTS/ para a pasta raiz de cada frente
# ---------------------------------------------------------------
echo ">> Reorganizando pastas"
for B in DDL DML DD; do
  for f in "$B"/SCRIPTS/*; do
    base="$(basename "$f")"
    # padroniza extensao .SQL -> .sql (DML_07 estava em maiusculo)
    base="${base%.SQL}"; [[ "$base" == "$(basename "$f")" ]] || base="$base.sql"
    git mv "$f" "$B/$base"
  done
  # README de cada branch e redundante com o README da raiz
  git rm -q "$B/README.md"
done

# Arquivos antigos da master (SCRIPTS/): DDL_01, 02, 03 e 05 sao identicos aos da branch DDL,
# entao podem sair. O arquivo conexao... e preservado em Outros/.
mkdir -p Outros
for f in SCRIPTS/*; do
  base="$(basename "$f")"
  if [[ "$base" == BD2_Exerc*DDL_* ]]; then
    git rm -q "$f"
  else
    git mv "$f" "Outros/$base"
  fi
done

git commit -q -m "Reorganiza repositorio em pastas DDL/, DML/, DD/ e Outros/"

echo
echo "Pronto. Estrutura final:"
git ls-tree -r --name-only HEAD | sed 's/^/  /'
echo
echo "Confira com 'git log --oneline --graph | head -30' e, se estiver tudo certo:"
echo "    git push origin master"
echo "(As branches DDL, DML e DD podem ser apagadas depois, se quiser: git push origin --delete DDL DML DD)"