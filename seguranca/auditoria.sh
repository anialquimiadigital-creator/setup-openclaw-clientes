#!/bin/bash
# Auditoria de segurança OpenClaw — Alquimia Digital
# Uso: bash auditoria.sh
# Ou remotamente: ssh root@IP 'bash -s' < auditoria.sh

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
FAIL=0

ok() { echo -e "${GREEN}✅ $1${NC}"; ((PASS++)); }
fail() { echo -e "${RED}❌ $1${NC}"; ((FAIL++)); }
warn() { echo -e "${YELLOW}⚠️  $1${NC}"; }

echo ""
echo "=================================="
echo " Auditoria de Segurança OpenClaw"
echo " Alquimia Digital"
echo " $(date)"
echo "=================================="
echo ""

# 1. Porta de rede
echo "--- 1. Porta de rede ---"
PORTS=$(ss -tlnp 2>/dev/null | grep openclaw)
if echo "$PORTS" | grep -q "0.0.0.0:18789\|:::18789"; then
  fail "Porta 18789 exposta na internet (0.0.0.0 ou ::)"
  echo "   Correção: openclaw config set gateway.bind loopback && openclaw gateway restart"
elif echo "$PORTS" | grep -qE "127\.0\.0\.1:18789|\[::1\]:18789"; then
  ok "Porta só em loopback (127.0.0.1 / ::1)"
else
  warn "Gateway não encontrado rodando"
fi
echo ""

# 2. allowInsecureAuth
echo "--- 2. Auth do controlUI ---"
INSECURE=$(openclaw config get gateway.controlUi.allowInsecureAuth 2>/dev/null)
if [ "$INSECURE" = "false" ]; then
  ok "allowInsecureAuth = false"
elif [ "$INSECURE" = "true" ]; then
  fail "allowInsecureAuth = true (inseguro)"
  echo "   Correção: openclaw config set gateway.controlUi.allowInsecureAuth false && openclaw gateway restart"
else
  warn "Não foi possível verificar allowInsecureAuth"
fi
echo ""

# 3. Skills de fontes desconhecidas
echo "--- 3. Skills instaladas ---"
CLAWHUB_ENABLED=$(openclaw skills list 2>/dev/null | grep "clawhub" | grep "ready\|enabled")
UNKNOWN_SKILLS=$(openclaw skills list 2>/dev/null | grep "✓ ready\|√ ready" | grep -v "openclaw-bundled\|openclaw-extra")
if [ -n "$CLAWHUB_ENABLED" ]; then
  fail "Skill 'clawhub' está ativa (marketplace de risco)"
  echo "   Correção: openclaw skills disable clawhub"
elif [ -n "$UNKNOWN_SKILLS" ]; then
  fail "Skills de fontes desconhecidas encontradas:"
  echo "$UNKNOWN_SKILLS"
else
  ok "Todas as skills são de fontes oficiais"
fi
echo ""

# 4. Permissões do config
echo "--- 4. Permissões do openclaw.json ---"
CONFIG_FILE="/root/.openclaw/openclaw.json"
if [ -f "$CONFIG_FILE" ]; then
  PERMS=$(stat -c "%a" "$CONFIG_FILE")
  if [ "$PERMS" = "600" ]; then
    ok "openclaw.json com permissão 600 (só root)"
  else
    fail "openclaw.json com permissão $PERMS (deve ser 600)"
    echo "   Correção: chmod 600 $CONFIG_FILE"
  fi
else
  warn "openclaw.json não encontrado em $CONFIG_FILE"
fi
echo ""

# 5. Telegram restrito
echo "--- 5. Restrição do Telegram ---"
DM_POLICY=$(openclaw config get channels.telegram.dmPolicy 2>/dev/null)
GROUP_POLICY=$(openclaw config get channels.telegram.groupPolicy 2>/dev/null)
ALLOW_FROM=$(openclaw config get channels.telegram.allowFrom 2>/dev/null)

if [[ "$DM_POLICY" == "allowlist" || "$DM_POLICY" == "pairing" ]]; then
  ok "dmPolicy = $DM_POLICY"
else
  fail "dmPolicy = $DM_POLICY (deve ser allowlist ou pairing)"
fi

if [ "$GROUP_POLICY" = "allowlist" ]; then
  ok "groupPolicy = allowlist"
else
  fail "groupPolicy = $GROUP_POLICY (deve ser allowlist)"
fi

if [ -n "$ALLOW_FROM" ] && [ "$ALLOW_FROM" != "[]" ]; then
  ok "allowFrom configurado: $ALLOW_FROM"
else
  fail "allowFrom vazio — qualquer usuário pode falar com o bot"
fi
echo ""

# 6. Comandos perigosos bloqueados
echo "--- 6. Comandos bloqueados ---"
DENY=$(openclaw config get gateway.nodes.denyCommands 2>/dev/null)
REQUIRED=("camera.snap" "sms.send" "contacts.add" "screen.record")
ALL_OK=true
for CMD in "${REQUIRED[@]}"; do
  if echo "$DENY" | grep -q "$CMD"; then
    true
  else
    fail "Comando não bloqueado: $CMD"
    ALL_OK=false
  fi
done
if $ALL_OK; then
  ok "Comandos perigosos bloqueados"
fi
echo ""

# 7. Systemd
echo "--- 7. Gateway systemd ---"
ENABLED=$(systemctl is-enabled openclaw-gateway 2>/dev/null)
ACTIVE=$(systemctl is-active openclaw-gateway 2>/dev/null)
if [ "$ENABLED" = "enabled" ]; then
  ok "Gateway enabled no systemd (sobrevive reboot)"
else
  fail "Gateway NÃO está enabled no systemd"
  echo "   Correção: systemctl enable openclaw-gateway"
fi
if [ "$ACTIVE" = "active" ]; then
  ok "Gateway ativo e rodando"
else
  fail "Gateway não está ativo"
  echo "   Correção: systemctl start openclaw-gateway"
fi
echo ""

# 8. Atualizações de segurança
echo "--- 8. Atualizações pendentes ---"
SEC_UPDATES=$(apt list --upgradable 2>/dev/null | grep -i security | wc -l)
if [ "$SEC_UPDATES" -eq 0 ]; then
  ok "Sem atualizações de segurança pendentes"
else
  fail "$SEC_UPDATES atualizações de segurança pendentes"
  echo "   Correção: apt-get update && apt-get upgrade -y && reboot"
fi
echo ""

# Resultado final
echo "=================================="
echo " RESULTADO"
echo "=================================="
echo -e " ${GREEN}Aprovados: $PASS${NC}"
echo -e " ${RED}Reprovados: $FAIL${NC}"
echo ""
if [ "$FAIL" -eq 0 ]; then
  echo -e "${GREEN}✅ APROVADO PARA ENTREGA${NC}"
else
  echo -e "${RED}❌ CORRIJA OS ITENS ACIMA ANTES DE ENTREGAR${NC}"
fi
echo ""
