# Checklist de Auditoria de Segurança — OpenClaw

> Execute este checklist SEMPRE antes de entregar um agente ao cliente.
> Para auditoria automática, use `auditoria.sh`.

## 1. Porta de rede

```bash
ss -tlnp | grep openclaw
```

**Resultado esperado:**
```
LISTEN  127.0.0.1:18789   ← só loopback (seguro)
LISTEN  [::1]:18789       ← só loopback IPv6 (seguro)
```

**Resultado REPROVADO:** qualquer `0.0.0.0:18789` ou IP público exposto.

**Correção:**
```bash
openclaw config set gateway.bind loopback
openclaw gateway restart
```

---

## 2. Autenticação do controlUI

```bash
openclaw config get gateway.controlUi.allowInsecureAuth
```

**Esperado:** `false`

**Correção:**
```bash
openclaw config set gateway.controlUi.allowInsecureAuth false
openclaw gateway restart
```

---

## 3. Skills instaladas

```bash
openclaw skills list
```

**Verificar:**
- Coluna `Source` deve conter apenas `openclaw-bundled` ou `openclaw-extra`
- **NUNCA** deve aparecer `clawhub` ou fonte desconhecida
- Skill `clawhub` deve estar `disabled`

**Se houver skill de fonte desconhecida:**
```bash
openclaw skills disable NOME_DA_SKILL
```

---

## 4. Permissões do arquivo de configuração

```bash
ls -la /root/.openclaw/openclaw.json
```

**Esperado:** `-rw------- 1 root root`

**Correção:**
```bash
chmod 600 /root/.openclaw/openclaw.json
```

---

## 5. Telegram restrito ao dono

```bash
openclaw config get channels.telegram.allowFrom
openclaw config get channels.telegram.dmPolicy
openclaw config get channels.telegram.groupPolicy
```

**Esperado:**
- `allowFrom`: só o ID do cliente
- `dmPolicy`: `allowlist` ou `pairing`
- `groupPolicy`: `allowlist`

---

## 6. Comandos perigosos bloqueados

```bash
openclaw config get gateway.nodes.denyCommands
```

**Esperado (mínimo):**
```json
["camera.snap", "camera.clip", "screen.record",
 "contacts.add", "calendar.add", "reminders.add",
 "sms.send", "sms.search"]
```

**Adicionar se faltar:**
```bash
openclaw config set gateway.nodes.denyCommands '["camera.snap","camera.clip","screen.record","contacts.add","calendar.add","reminders.add","sms.send","sms.search"]'
```

---

## 7. Gateway rodando como systemd (sobrevive reboot)

```bash
systemctl is-enabled openclaw-gateway
systemctl is-active openclaw-gateway
```

**Esperado:** `enabled` e `active`

**Correção:**
```bash
systemctl enable --now openclaw-gateway
```

---

## 8. Atualizações pendentes

```bash
apt list --upgradable 2>/dev/null | grep -i security | wc -l
```

**Se > 0:** aplicar atualizações de segurança:
```bash
apt-get update && apt-get upgrade -y
reboot
```

---

## Resultado final

| Item | Status |
|---|---|
| Porta só loopback | ✅ / ❌ |
| allowInsecureAuth false | ✅ / ❌ |
| Skills só fontes oficiais | ✅ / ❌ |
| Permissão 600 no config | ✅ / ❌ |
| Telegram restrito | ✅ / ❌ |
| Comandos perigosos bloqueados | ✅ / ❌ |
| Gateway enabled no systemd | ✅ / ❌ |
| Atualizações em dia | ✅ / ❌ |

**Aprovado para entrega:** todos os itens ✅
