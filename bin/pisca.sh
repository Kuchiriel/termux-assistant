#!/data/data/com.termux/files/usr/bin/bash
# pisca.sh - pisca-pisca a lanterna do celular (termux-torch).
#
#   pisca.sh                 # menu interativo (precisa de TTY)
#   pisca.sh rapido          # 10 Hz, 30 s
#   pisca.sh lento 60        # 2 Hz, 60 s
#   pisca.sh rapido 10       # 10 Hz, 10 s
#
# Garantias:
#   - a lanterna SEMPRE desliga ao terminar (inclusive Ctrl+C / erro);
#   - funciona sem TTY (util em widget/script): sem argumentos em modo nao
#     interativo, usa rapido por 30 s;
#   - nao trava em loop infinito sem saida.

set -uo pipefail

MODELO="rapido"
SEGUNDOS=30
ON=0.05
OFF=0.05

uso() {
  cat <<'EOF'
pisca.sh - pisca a lanterna (termux-torch)

  pisca.sh [rapido|lento] [segundos]
    rapido  ~10 Hz (padrao, 30 s)
    lento   ~2 Hz  (60 s)

Exemplos:
  pisca.sh lento 120
  pisca.sh rapido 10
EOF
}

case "${1:-}" in
  rapido) MODELO=rapido; SEGUNDOS="${2:-30}" ;;
  lento)  MODELO=lento;  SEGUNDOS="${2:-60}"; ON=0.25; OFF=0.25 ;;
  -h|--help) uso; exit 0 ;;
  "") ;;
  *) uso; exit 2 ;;
esac

case "$SEGUNDOS" in
  ''|*[!0-9]*) echo "segundos invalido: $SEGUNDOS" >&2; exit 2 ;;
esac
[[ "$SEGUNDOS" -gt 3600 ]] && SEGUNDOS=3600

# menu apenas se houver TTY e nenhum argumento
if [[ $# -eq 0 && -t 0 ]]; then
  echo "Escolha o modo da lanterna:"
  echo "1) Rapido (alta frequencia, ~10 Hz)"
  echo "2) Lento (baixa frequencia, ~2 Hz)"
  read -r -p "Opcao (1 ou 2, Enter=1): " opcao
  case "${opcao:-1}" in
    2) MODELO=lento; SEGUNDOS=60; ON=0.25; OFF=0.25 ;;
    *) MODELO=rapido; SEGUNDOS=30 ;;
  esac
fi

apagar() {
  if (( ON == 1 )); then
    termux-torch off >/dev/null 2>&1 || true
    ON=0
  fi
}
trap apagar EXIT INT TERM

faltam=$(date +%s)
fim=$((faltam + SEGUNDOS))
echo "Piscando ($MODELO) por ${SEGUNDOS}s... Ctrl+C para parar."

while (( $(date +%s) < fim )); do
  termux-torch on  >/dev/null 2>&1 && ON=1
  sleep "$ON"
  termux-torch off >/dev/null 2>&1 && ON=0
  sleep "$OFF"
done

apagar
echo "Pronto. Lanterna desligada."
