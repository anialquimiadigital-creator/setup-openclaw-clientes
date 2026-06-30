# Setup OpenClaw — Alquimia Digital

Repositório de onboarding para configuração de agentes OpenClaw com Telegram para clientes.

Baseado na metodologia do Denderson, adaptado pela Alquimia Digital com camada extra de segurança.

## O que é

OpenClaw é um framework open-source que transforma LLMs em agentes autônomos rodando 24/7. Este repo contém tudo para instalar, configurar e auditar um agente seguro para um cliente.

## Estrutura

```
├── README.md                   — este arquivo
├── COMO-USAR.md                — guia por cliente (leia antes de começar)
├── prompt-instalador.txt       — prompt mágico para Claude Code instalar via SSH
├── bootstrap.sh                — instala todas as dependências na VPS
│
├── seguranca/
│   ├── 00-SEGURANCA.md         — regras de segurança (vai para o workspace do agente)
│   └── 01-AUDITORIA.md         — checklist de auditoria pós-instalação
│   └── auditoria.sh            — script que roda a auditoria automaticamente
│
├── workspace/                  — arquivos de identidade do agente (personalize por cliente)
│   ├── SOUL.md                 — personalidade
│   ├── AGENTS.md               — regras operacionais
│   ├── MEMORY.md               — estrutura de memória
│   ├── USER.md                 — dados do dono
│   ├── IDENTITY.md             — identidade do agente
│   └── STARTUP.md              — comportamento ao iniciar
│
├── config/
│   └── openclaw-template.json  — template de configuração segura
│
└── docs/
    ├── GLM-vs-GPT.md           — comparativo de LLMs
    ├── GLM-SETUP.md            — setup com GLM (Z.ai, mais barato)
    ├── GPT-SETUP.md            — setup com GPT Codex (ChatGPT Plus, OAuth)
    └── MIGRACAO.md             — como trocar de LLM sem reinstalar
```

## Pré-requisitos por cliente

- VPS Ubuntu 22.04+ (mínimo 4GB RAM, recomendado 8GB)
- Conta Telegram (para criar o bot no @BotFather)
- Uma das opções de LLM:
  - **GLM** — API key Z.ai (~US$50-80/mês)
  - **GPT Codex** — Assinatura ChatGPT Plus (US$20-200/mês, sem API key)

## Fluxo de trabalho por cliente

1. Leia `COMO-USAR.md`
2. Preencha os dados do cliente (nome, Telegram ID, nome do agente)
3. Cole `prompt-instalador.txt` no Claude Code e deixe instalar
4. Personalize os arquivos de `workspace/` com a identidade do agente
5. Rode `seguranca/auditoria.sh` para validar a segurança
6. Entregue o agente funcionando

## Créditos

Metodologia original: [Denderson](https://github.com/denderson2013-bot/agente-openclaw-telegram-setup-alunos-denderson)
Adaptação e camada de segurança: Alquimia Digital
