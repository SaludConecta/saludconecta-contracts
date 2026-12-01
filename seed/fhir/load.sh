#!/usr/bin/env bash
# Carga los datos ficticios en los dos servidores HAPI FHIR locales.
set -euo pipefail
A_URL="${FHIR_A_URL:-http://localhost:8091/fhir}"
B_URL="${FHIR_B_URL:-http://localhost:8092/fhir}"
cd "$(dirname "$0")"
for pair in "fuente-a.bundle.json|$A_URL" "fuente-b.bundle.json|$B_URL"; do
  file="${pair%%|*}"; url="${pair##*|}"
  echo "Cargando $file en $url ..."
  curl -sf -X POST "$url" -H "Content-Type: application/fhir+json" --data-binary "@$file" > /dev/null
done
echo "Listo."
