#!/usr/bin/env bash
set -euo pipefail

LP_DIR="lps/gravetos_escuro"
SRC_IMAGE="$LP_DIR/imagens/arte_capa.jpg"
STORE_COVER="$LP_DIR/booklet/cover-3000x3000.jpg"
WEB_COVER="$LP_DIR/web/cover.jpg"
PUBLIC_DIR="public/lps/gravetos-no-escuro"

mkdir -p "$LP_DIR/booklet" "$LP_DIR/web" "$PUBLIC_DIR"

if [ ! -f "$SRC_IMAGE" ]; then
  echo "Erro: Imagem de origem não encontrada em $SRC_IMAGE"
  exit 1
fi

echo "==> Gerando capa 3000x3000px (Padrão das Lojas / Distribuição)..."
if command -v magick >/dev/null 2>&1; then
  magick "$SRC_IMAGE" -filter Lanczos -resize 3000x3000! -unsharp 0x0.75+0.75+0.008 -quality 95 "$STORE_COVER"
  magick "$SRC_IMAGE" -filter Lanczos -resize 1400x1400 -quality 90 "$WEB_COVER"
else
  cp "$SRC_IMAGE" "$STORE_COVER"
  sips -z 3000 3000 "$STORE_COVER" >/dev/null
  cp "$SRC_IMAGE" "$WEB_COVER"
  sips -z 1400 1400 "$WEB_COVER" >/dev/null
fi

cp "$WEB_COVER" "$PUBLIC_DIR/cover.jpg"

if [ -d "$LP_DIR/imagens/faixas" ]; then
  echo "==> Redimensionando capas das faixas para 1400x1400px (Bandcamp & Web)..."
  mkdir -p "$PUBLIC_DIR/tracks" "$LP_DIR/master/bandcamp_art"
  for img in "$LP_DIR/imagens/faixas"/*.jpg; do
    [ -e "$img" ] || continue
    base=$(basename "$img")
    if command -v magick >/dev/null 2>&1; then
      magick "$img" -filter Lanczos -resize 1400x1400! -unsharp 0x0.75+0.75+0.008 -quality 95 "$img"
    else
      sips -z 1400 1400 "$img" >/dev/null
    fi
    cp "$img" "$PUBLIC_DIR/tracks/$base"
  done

  cp "$LP_DIR/imagens/faixas/01-heranca-de-sal.jpg" "$LP_DIR/master/bandcamp_art/01 Herança de Sal.jpg"
  cp "$LP_DIR/imagens/faixas/02-a-mascara-racha.jpg" "$LP_DIR/master/bandcamp_art/02 A Máscara Racha.jpg"
  cp "$LP_DIR/imagens/faixas/03-o-intruso-de-terno.jpg" "$LP_DIR/master/bandcamp_art/03 O Intruso de Terno.jpg"
  cp "$LP_DIR/imagens/faixas/04-o-saldo-nao-da.jpg" "$LP_DIR/master/bandcamp_art/04 O Saldo Não Dá.jpg"
  cp "$LP_DIR/imagens/faixas/05-partiu-sem-sair-do-lugar.jpg" "$LP_DIR/master/bandcamp_art/05 Partiu Sem Sair do Lugar.jpg"
  cp "$LP_DIR/imagens/faixas/06-ancora-no-olhar.jpg" "$LP_DIR/master/bandcamp_art/06 Âncora no Olhar.jpg"
  cp "$LP_DIR/imagens/faixas/07-a-ponte-que-nao-quebra.jpg" "$LP_DIR/master/bandcamp_art/07 A Ponte Que Não Quebra.jpg"
  cp "$LP_DIR/imagens/faixas/08-o-nosso-altar.jpg" "$LP_DIR/master/bandcamp_art/08 O Nosso Altar.jpg"
  cp "$LP_DIR/imagens/faixas/09-isso-e-um-tunel.jpg" "$LP_DIR/master/bandcamp_art/09 Isso é um Túnel.jpg"
fi

echo "==> Dimensões verificadas:"
sips -g pixelWidth -g pixelHeight "$STORE_COVER" "$WEB_COVER"
echo "==> Capas salvas em:"
echo "    - $STORE_COVER (3000x3000px)"
echo "    - $WEB_COVER (1400x1400px)"
echo "    - $PUBLIC_DIR/cover.jpg"
