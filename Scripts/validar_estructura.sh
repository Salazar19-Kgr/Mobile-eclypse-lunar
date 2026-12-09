#!/usr/bin/env bash
# Valida estructura del repo, nombres de migraciones, RLS en cada tabla y ausencia de secretos.
set -u
fail=0

for d in Game/scenes Game/scripts Game/tests Documentation Backend Cloudflare Database/migrations Scripts Tests .github/workflows; do
  [ -d "$d" ] || { echo "FALTA carpeta: $d"; fail=1; }
done

for f in README.md CHANGELOG.md wrangler.jsonc package.json .gitignore Game/project.godot Web/index.html; do
  [ -f "$f" ] || { echo "FALTA archivo: $f"; fail=1; }
done

shopt -s nullglob
migs=(Database/migrations/*.sql)
[ ${#migs[@]} -gt 0 ] || { echo "No hay migraciones"; fail=1; }
for f in "${migs[@]}"; do
  case "$(basename "$f")" in
    [0-9][0-9][0-9][0-9]_*.sql) ;;
    *) echo "Nombre de migracion invalido: $f (usa NNNN_nombre.sql)"; fail=1 ;;
  esac
done

# Toda tabla de public debe activar RLS en alguna migracion
if [ ${#migs[@]} -gt 0 ]; then
  all="$(cat "${migs[@]}")"
  for t in $(printf '%s\n' "$all" | grep -oE 'create table public\.[a-z_]+' | awk -F. '{print $2}' | sort -u); do
    printf '%s\n' "$all" | grep -qE "alter table public\.$t enable row level security" \
      || { echo "Tabla sin RLS: public.$t"; fail=1; }
  done
fi

# Busqueda de secretos
if grep -rIlE "sb_secret_|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|service_role[\"' :=]+eyJ" \
     --exclude-dir=.git --exclude-dir=node_modules --exclude=validar_estructura.sh . ; then
  echo "POSIBLE SECRETO en los archivos de arriba"
  fail=1
fi

if [ "$fail" -eq 0 ]; then echo "OK: estructura, migraciones, RLS y secretos"; fi
exit "$fail"
