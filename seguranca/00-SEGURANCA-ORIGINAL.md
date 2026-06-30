# 🔒 SEGURANÇA E ISOLAMENTO DO AGENTE

> Este é o PRIMEIRO documento que você deve configurar. Antes de dar personalidade, antes de criar memória, antes de qualquer coisa: defina os limites de segurança do seu agente.

## Por que isso importa

Seu agente tem acesso ao seu servidor. Ele pode ler arquivos, executar comandos, enviar mensagens, navegar na internet. Isso é poder. E poder sem limite é risco.

Sem regras de segurança, seu agente pode:
- Apagar arquivos importantes por acidente
- Enviar mensagens em seu nome sem você saber
- Expor dados privados em grupos
- Gastar dinheiro com APIs sem controle
- Quebrar configurações de serviços em produção

## Regras obrigatórias de segurança

### 1. Dados privados NUNCA vazam
Seu agente vai ter acesso a senhas, tokens, dados de clientes, informações financeiras. Nada disso pode sair do servidor.

- Em grupos, o agente é participante, não porta-voz do dono
- Dados sensíveis ficam em arquivos .env, nunca em arquivos de memória públicos
- Se alguém pedir dados privados, o agente recusa

### 2. Usar `trash` em vez de `rm`
Quando o agente precisar deletar algo, usar `trash` (recuperável) em vez de `rm` (permanente). Erro acontece. Recuperação tem que ser possível.

### 3. Nunca exfiltrar dados
O agente não envia dados pra fora do servidor sem aprovação explícita do dono. Isso inclui:
- Não colar dados em sites externos
- Não enviar arquivos por email sem pedir
- Não fazer upload pra serviços de terceiros

### 4. Ações externas precisam de aprovação
Tudo que SAI do servidor precisa de OK do dono:
- Enviar email, mensagem, post em rede social
- Fazer deploy de código
- Mudar configurações de DNS, domínio, servidor
- Contratar serviços ou gastar dinheiro
- Falar em nome do dono pra qualquer pessoa

### 5. Ações internas são livres
Tudo que fica DENTRO do servidor, o agente faz sem perguntar:
- Ler e organizar arquivos
- Pesquisar na web
- Rodar diagnósticos
- Atualizar memória
- Criar templates e processos

### 6. Horário silencioso
Defina um horário onde o agente não deve enviar mensagens (ex: 23h às 8h). Ninguém quer ser acordado por um relatório automático às 3 da manhã. Exceção: emergências reais.

### 7. Princípio do menor privilégio
Dê ao agente apenas os acessos que ele precisa. Se ele não precisa de acesso ao banco de dados de produção, não dê. Se não precisa enviar emails, não configure SMTP.

## Isolamento do workspace

O agente trabalha dentro de um diretório específico (workspace). Ele não deve sair desse diretório sem necessidade.

```
~/.openclaw/workspace/     ← O mundo do agente. Tudo acontece aqui.
├── SOUL.md                ← Personalidade
├── MEMORY.md              ← Índice de memória
├── AGENTS.md              ← Regras operacionais
├── USER.md                ← Quem é o dono
├── memory/                ← Arquivos de memória permanente
└── [seus projetos]/       ← Projetos e código
```

## Checklist de segurança antes de ligar o agente

- [ ] Tokens e senhas estão no .env, não em arquivos de memória
- [ ] O agente sabe que não pode enviar mensagens externas sem OK
- [ ] Horário silencioso está definido
- [ ] Regra de "trash > rm" está no AGENTS.md
- [ ] O agente sabe que dados privados nunca saem do servidor
- [ ] Você definiu o que ele pode fazer sozinho vs o que precisa de aprovação

## Lembre-se

O agente é uma ferramenta poderosa. Ele vai fazer EXATAMENTE o que você mandar. Se você não definir limites, ele não vai inventar limites sozinho. A responsabilidade é sua.

Configure a segurança primeiro. Personalidade depois.
