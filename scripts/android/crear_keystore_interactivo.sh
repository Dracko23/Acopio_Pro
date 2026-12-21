#!/usr/bin/env bash
# Genera un keystore Release privado FUERA del repositorio (vigencia >= 25 años).
# Nunca solicita contraseñas por argumentos ni imprime secretos.
set -euo pipefail

DEST_DIR="${1:-$HOME/lactoruta_privado}"
KEYSTORE="$DEST_DIR/lactoruta-release.jks"
CERT_DER="$DEST_DIR/lactoruta_publico.der"
ALIAS="lactoruta_release"

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
case "$(realpath -m "$DEST_DIR")" in
  "$REPO_ROOT"* )
    echo "ERROR: El destino debe estar FUERA del repositorio Git ($REPO_ROOT)." >&2
    exit 1
    ;;
esac

if [ -e "$KEYSTORE" ]; then
  echo "AVISO: Ya existe $KEYSTORE. No se sobrescribe ninguna llave existente." >&2
  exit 0
fi

mkdir -p "$DEST_DIR"
chmod 700 "$DEST_DIR"

echo "Generando keystore privado (RSA 2048, validez 10000 días ≈ 27.4 años)..."
keytool -genkeypair -v \
  -keystore "$KEYSTORE" \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias "$ALIAS"

keytool -exportcert \
  -keystore "$KEYSTORE" \
  -alias "$ALIAS" \
  -file "$CERT_DER"

chmod 600 "$KEYSTORE"
echo "Listo. Certificado público: $CERT_DER"
echo "Ahora crea manualmente mobile_app/android/key.properties desde key.properties.example"
echo "(con storeFile relativo a mobile_app/android/app/). Guarda respaldo seguro del .jks."
