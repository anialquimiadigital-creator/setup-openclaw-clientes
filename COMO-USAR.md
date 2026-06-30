# Como usar este repositório com cada cliente

> Leia este arquivo antes de começar qualquer instalação.

## Dados que você precisa coletar do cliente

| Dado | Onde obter |
|---|---|
| IP da VPS | Painel da Hetzner/Hostinger/DigitalOcean |
| Senha root da VPS | Email do provedor |
| Nome do agente | O cliente decide (ex: Sofia, Lucas, Mari) |
| Nome do cliente | O cliente informa |
| Nicho/empresa | O cliente informa |
| Telegram ID do cliente | Cliente manda msg para @userinfobot |
| Token do bot Telegram | Cliente cria no @BotFather |
| LLM escolhido | GLM (mais barato) ou GPT Codex (mais robusto) |
| API key Z.ai | Só se escolher GLM |

## Passo a passo

### 1. Instalação (5-10 min)

Cole o conteúdo de `prompt-instalador.txt` no Claude Code do seu PC, substituindo os placeholders:
- `{{NOME_AGENTE}}` — nome do agente do cliente
- `{{NOME_CLIENTE}}` — nome do cliente
- `{{LLM}}` — GLM ou GPT

O Claude Code faz SSH na VPS, instala tudo e sobe o agente.

### 2. Personalizar o agente

Copie os arquivos de `workspace/` para o servidor do cliente e edite:

```bash
scp -r workspace/* root@IP_CLIENTE:/root/.openclaw/workspace/
```

Edite `USER.md` com os dados reais do cliente.
Edite `SOUL.md` com a personalidade combinada.

### 3. Auditoria de segurança (obrigatório)

Sempre rode a auditoria antes de entregar:

```bash
ssh root@IP_CLIENTE 'bash -s' < seguranca/auditoria.sh
```

Salve o resultado. Entregue ao cliente junto com o agente.

## Checklist de entrega

- [ ] Agente respondendo no Telegram
- [ ] Auditoria de segurança rodada e aprovada
- [ ] Porta não exposta na internet (só loopback)
- [ ] Nenhuma skill do ClawHub instalada
- [ ] `allowInsecureAuth` setado para false
- [ ] Permissões do openclaw.json como -rw------- (600)
- [ ] `00-SEGURANCA.md` copiado para o workspace do agente
- [ ] Cliente orientado sobre o que o agente pode e não pode fazer

## Configurações de segurança obrigatórias

Sempre verifique esses itens no `openclaw.json` antes de entregar:

```json
"gateway": {
  "bind": "loopback",
  "controlUi": {
    "allowInsecureAuth": false
  },
  "nodes": {
    "denyCommands": [
      "camera.snap", "camera.clip", "screen.record",
      "contacts.add", "calendar.add", "reminders.add",
      "sms.send", "sms.search"
    ]
  }
},
"channels": {
  "telegram": {
    "dmPolicy": "allowlist",
    "groupPolicy": "allowlist",
    "allowFrom": ["ID_TELEGRAM_DO_CLIENTE"]
  }
}
```

## Problemas comuns

**Gateway não sobe após instalação:**
```bash
journalctl -u openclaw-gateway -n 50
openclaw doctor
```

**Cliente não consegue falar com o bot:**
- Verificar se o Telegram ID está em `allowFrom`
- Verificar se o token do bot está correto
- Rodar `openclaw doctor`

**OAuth do GPT Codex expirou:**
```bash
openclaw configure  # refaz o login OAuth
```

**Restaurar backup se config quebrar:**
```bash
cp /root/.openclaw/openclaw.json.last-good /root/.openclaw/openclaw.json
systemctl restart openclaw-gateway
```
