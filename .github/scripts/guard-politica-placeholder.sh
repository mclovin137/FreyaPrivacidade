#!/usr/bin/env bash
#
# Guarda de placeholder da política de privacidade (E21, task 0114, CA3).
#
# Impede publicar a política com pergunta aberta: controlador ou encarregado inventados ou "a
# preencher" viram passivo regulatório. Falha FECHADO: arquivo ausente, ilegível, vazio, comentário
# HTML sem fechar ou degenerado, seção mínima faltando = reprova. Só passa com o texto visível limpo.
#
# O texto é normalizado antes da análise: remove CR, troca NBSP por espaço e colchetes de largura
# total por `[` e `]`. Caracteres invisíveis de formatação NÃO são removidos: no texto visível,
# qualquer um reprova (U+00AD, U+034F, U+180E, U+200B-200F, U+202A-202E, U+2060-2064, U+2066-2069,
# U+FE00-FE0F, U+FEFF, inclusive BOM). Reprova também qualquer entidade numérica (`&#`) visível e
# `&lbrack;`/`&lsqb;` seguidos de `pendente`.
#
# Reprova (exit 1) quando, FORA de comentário HTML `<!-- ... -->`:
#   - há qualquer `PENDENTE` visível: marcador `[[PENDENTE:<id>]]` (qualquer caixa, com espaços, com
#     um ou mais colchetes, quebrado em linhas, sem `]]`, sem id) ou a palavra PENDENTE em maiúsculas;
#   - há placeholder genérico: TODO, TBD, XXX (maiúsculas, palavra inteira), `<preencher>` ou `{{`;
#   - falta uma seção mínima (CA1). Cada uma exige TÍTULO (`#`) próprio: controlador, encarregado,
#     canal, "transferência internacional" (as duas palavras) e direitos. Um título só pode cumprir
#     uma seção, exceto o par "encarregado + canal" (a política os junta); título com mais seções
#     que isso não conta para nenhuma;
#   - falta "Versão <número>" (o número deve vir colado à palavra) ou uma data VÁLIDA no texto
#     visível (AAAA-MM-DD ou DD/MM/AAAA, com o dia dentro do mês, ano bissexto incluído); data com
#     formato de data e valor impossível (2026-99-99, 2026-02-31) também reprova.
# Comentário HTML termina em `-->` ou `--!>` (como no HTML5). `<!-->` e `<!--->` (comentários vazios
# do HTML5) reprovam, porque um renderizador e este guard discordariam sobre o que está escondido.
# Dentro de comentário nada conta (a tabela de marcadores pode ficar ali).
#
# LIMITAÇÃO CONHECIDA: o guard não entende blocos de código Markdown. Um `<!-- ... -->` dentro de um
# bloco cercado ou em código inline é tratado como comentário (o renderizador o mostraria como
# texto). A política não usa blocos de código; se passar a usar, revisar. Também não detecta
# homóglifos (letras cirílicas ou gregas no lugar de latinas em `PENDENTE`): isso fica com a revisão
# humana (CA4).
#
# Imprime apenas "linha N: ..." com o id do marcador ou o token achado; nunca o conteúdo da linha.
#
# Uso: guard-politica-placeholder.sh [caminho-da-política]
#      (padrão: docs/privacidade/politica-de-privacidade.md na raiz do repositório; quem decide se esse
#      caminho é vigiado é guard-politica-publicada.sh, que o CI chama)
set -uo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ARQ="${1:-$RAIZ/docs/privacidade/politica-de-privacidade.md}"

[ -f "$ARQ" ] || { echo "política ausente (ou não é arquivo regular): $ARQ" >&2; exit 1; }
[ -r "$ARQ" ] || { echo "política ilegível: $ARQ" >&2; exit 1; }
[ -n "$(tr -d ' \t\r\n' < "$ARQ" 2>/dev/null | head -c 1)" ] || { echo "política vazia: $ARQ" >&2; exit 1; }

# Normaliza (CR, NBSP, colchetes de largura total) e entrega ao awk por stdin:
# o caminho nunca vira operando do awk (um nome `x=y` seria lido como atribuição).
LC_ALL=C sed -e 's/\r//g' \
  -e 's/\xC2\xA0/ /g' \
  -e 's/\xEF\xBC\xBB/[/g' -e 's/\xEF\xBC\xBD/]/g' < "$ARQ" \
  | LC_ALL=C awk -- '
function relatar(n, msg) { print "linha " n ": " msg; falhas++ }
function data_valida(ano, mes, dia,   m, d, max) {
  m = mes + 0; d = dia + 0
  if (m < 1 || m > 12) return 0
  max = DIAS[m]
  if (m == 2 && ((ano % 4 == 0 && ano % 100 != 0) || ano % 400 == 0)) max = 29
  if (d < 1 || d > max) return 0
  return 1
}
BEGIN {
  emcom = 0; falhas = 0; n = 0
  split("31 28 31 30 31 30 31 31 30 31 30 31", DIAS, " ")
  # sequências UTF-8 de caracteres invisíveis de formatação (awk em LC_ALL=C: bytes)
  ninv = 0
  INV[++ninv] = "\302\255"
  for (b = 139; b <= 143; b++) INV[++ninv] = "\342\200" sprintf("%c", b)
  for (b = 170; b <= 174; b++) INV[++ninv] = "\342\200" sprintf("%c", b)
  for (b = 160; b <= 164; b++) INV[++ninv] = "\342\201" sprintf("%c", b)
  INV[++ninv] = "\357\273\277"
  INV[++ninv] = "\315\217"                                           # U+034F
  INV[++ninv] = "\341\240\216"                                       # U+180E
  for (b = 166; b <= 169; b++) INV[++ninv] = "\342\201" sprintf("%c", b)  # U+2066-2069
  for (b = 128; b <= 143; b++) INV[++ninv] = "\357\270" sprintf("%c", b)  # U+FE00-FE0F
}
{
  n++
  linha = $0
  vis = ""
  # remove comentários HTML, inclusive multilinha, preservando as quebras de linha
  while (length(linha) > 0) {
    if (emcom) {
      i = index(linha, "-->"); j = index(linha, "--!>"); tam = 3
      if (i == 0 || (j > 0 && j < i)) { i = j; tam = 4 }
      if (i == 0) { linha = ""; break }
      linha = substr(linha, i + tam); emcom = 0
    } else {
      i = index(linha, "<!--")
      if (i == 0) { vis = vis linha; linha = ""; break }
      vis = vis substr(linha, 1, i - 1)
      linha = substr(linha, i + 4); emcom = 1
      if (substr(linha, 1, 1) == ">" || substr(linha, 1, 2) == "->") { degenerado = n }
    }
  }
  V[n] = vis
  T = T vis "\n"
}
END {
  if (emcom) { print "comentário HTML sem fechar (o resto do arquivo ficaria escondido do guard)"; falhas++ }
  if (degenerado) relatar(degenerado, "comentário HTML degenerado (<!--> ou <!--->)")

  # marcadores: busca no texto visível inteiro (pega os quebrados em várias linhas)
  resto = tolower(T); base = 0
  while (match(resto, /\[+[ \t\n]*pendente/)) {
    ini = base + RSTART
    pos = substr(T, 1, ini - 1); ln = gsub(/\n/, "\n", pos) + 1
    trecho = substr(resto, RSTART + RLENGTH, 80)
    id = trecho; sub(/\]\].*/, "", id); sub(/^[ \t\n]*:/, "", id); gsub(/[^a-z0-9_-]/, "", id)
    if (id == "") id = "(sem id)"
    relatar(ln, "marcador PENDENTE aberto: " substr(id, 1, 40))
    base += RSTART + RLENGTH - 1
    resto = substr(resto, RSTART + RLENGTH)
  }

  for (k = 1; k <= n; k++) {
    s = V[k]
    for (q = 1; q <= ninv; q++) if (index(s, INV[q]) > 0) { relatar(k, "caractere invisível de formatação"); break }
    if (index(s, "&#") > 0) relatar(k, "entidade numérica (&#) no texto visível")
    if (tolower(s) ~ /(&lbrack;|&lsqb;)+[ \t]*pendente/) relatar(k, "marcador com entidade HTML no colchete")
    if (s ~ /PENDENTE/ && s !~ /\[+[ \t]*[Pp][Ee][Nn][Dd][Ee][Nn][Tt][Ee]/) relatar(k, "palavra PENDENTE fora de marcador")
    if (s ~ /(^|[^A-Za-z0-9])TODO([^A-Za-z0-9]|$)/) relatar(k, "placeholder TODO")
    if (s ~ /(^|[^A-Za-z0-9])TBD([^A-Za-z0-9]|$)/)  relatar(k, "placeholder TBD")
    if (s ~ /(^|[^A-Za-z0-9])XXX([^A-Za-z0-9]|$)/)  relatar(k, "placeholder XXX")
    if (tolower(s) ~ /<preencher>/)                 relatar(k, "placeholder <preencher>")
    if (index(s, "{{") > 0)                         relatar(k, "placeholder {{")

    # seções: um título só cumpre uma seção (exceto o par encarregado + canal)
    ls = tolower(s)
    if (ls ~ /^ ? ? ?#+ /) {
      c = index(ls, "controlador") > 0
      e = index(ls, "encarregad") > 0
      a = index(ls, "canal") > 0
      d = index(ls, "direitos") > 0
      t = (index(ls, "transfer") > 0 && index(ls, "internacional") > 0)
      tot = c + e + a + d + t
      if (tot == 1 || (tot == 2 && e && a)) {
        if (c) h_ctrl = 1
        if (e) h_enc = 1
        if (a) h_canal = 1
        if (d) h_dir = 1
        if (t) h_tr = 1
      } else if (tot > 1) {
        relatar(k, "título cobre seções demais: cada seção exige título próprio")
      }
    }

    if (s ~ /([Vv]ers(ão|ao)|VERS(ÃO|AO))[ \t*:]*[Vv]?[0-9]+/) h_ver = 1

    # datas: ISO e DD/MM/AAAA, com valor validado
    r = s
    while (match(r, /[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) {
      x = substr(r, RSTART, RLENGTH)
      if (data_valida(substr(x, 1, 4), substr(x, 6, 2), substr(x, 9, 2))) h_data = 1
      else relatar(k, "data com valor impossível")
      r = substr(r, RSTART + RLENGTH)
    }
    r = s
    while (match(r, /[0-9][0-9]\/[0-9][0-9]\/[0-9][0-9][0-9][0-9]/)) {
      x = substr(r, RSTART, RLENGTH)
      if (data_valida(substr(x, 7, 4), substr(x, 4, 2), substr(x, 1, 2))) h_data = 1
      else relatar(k, "data com valor impossível")
      r = substr(r, RSTART + RLENGTH)
    }
  }
  if (!h_ctrl)  { print "seção ausente: controlador"; falhas++ }
  if (!h_enc)   { print "seção ausente: encarregado"; falhas++ }
  if (!h_canal) { print "seção ausente: canal do titular"; falhas++ }
  if (!h_tr)    { print "seção ausente: transferência internacional"; falhas++ }
  if (!h_dir)   { print "seção ausente: direitos"; falhas++ }
  if (!h_ver)   { print "versão ausente (esperado \"versão <número>\" colado, no texto visível)"; falhas++ }
  if (!h_data)  { print "data válida ausente (esperado AAAA-MM-DD ou DD/MM/AAAA no texto visível)"; falhas++ }
  exit(falhas > 0 ? 1 : 0)
}
'
rcs=("${PIPESTATUS[@]}"); rc_sed=${rcs[0]}; rc_awk=${rcs[1]}
if [ "$rc_sed" -ne 0 ] || [ "$rc_awk" -ne 0 ]; then
  echo "guard-politica-placeholder: REPROVADO ($ARQ)" >&2
  exit 1
fi
echo "guard-politica-placeholder: ok"
