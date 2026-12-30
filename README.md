# Delphi_Thread — Exemplo de TThread com barra de progresso

Exemplo simples, de 2021, de uso de `TThread` em Delphi (VCL). Uma tarefa paralela (`TTarefaParalela`) avança uma `TProgressBar` de 1 a 100 sem congelar a tela principal.

> Projeto de estudo.

## Estado atual e validação

O exemplo agora compara duas abordagens corretas em paralelo:

| Unidade | Abordagem |
|---|---|
| `un_tarefaParalela.pas` | `TThread` com `TThread.Queue` |
| `un_tarefaPPL.pas` | PPL, com `TTask.Run` e `TThread.Queue` |

O formulário oferece **Rodar TThread**, **Rodar TTask**, **Rodar ambas** e
**Cancelar**, além da aba **Errado vs. Certo**. As unidades de trabalho não
referenciam controles VCL; o formulário aplica o progresso somente na thread
principal. Exceções são capturadas e apresentadas com segurança.

### Roteiro de teste manual

1. Abra `Thread.dproj` no Delphi e execute com F9.
2. Clique em **Rodar ambas** e teste a responsividade pelo botão apropriado.
3. Clique em **Cancelar** antes de 100%.
4. Com tarefas rodando, tente fechar a janela: o cancelamento será solicitado
   e o fechamento ficará bloqueado até o término.
5. Consulte [os erros comuns](docs/erros-comuns.md).

## Arquivos

| Arquivo | Conteúdo |
|---------|----------|
| `Thread.dpr` / `Thread.dproj` | Projeto Delphi |
| `un_principal.pas/.dfm` | Formulário, barras, cancelamento e aba comparativa |
| `un_tarefaParalela.pas` | `TTarefaParalela`: trabalho em `TThread`, progresso em fila e tratamento de exceção |
| `un_tarefaPPL.pas` | `TTarefaPPL`: trabalho com `TTask.Run`, flag atômica e callbacks em fila |
| `docs/erros-comuns.md` | Explicação dos erros de concorrência demonstrados |

## Conceitos demonstrados

- Herdar de `TThread` e sobrescrever `Execute`.
- Criação suspensa e início explícito com `Start`.
- Entrega de progresso com `TThread.Queue`, sem acesso à VCL na thread de trabalho.
- `TTask.Run` da PPL, cancelamento cooperativo e callbacks de erro/fim.

## Boas práticas aplicadas

- Componentes VCL são atualizados só pela thread principal: o trabalho enfileira um callback com `TThread.Queue` e o formulário aplica o valor à barra.
- A thread é criada suspensa (`Create(True)`) e iniciada com `Start`, sem o antigo `Suspend`/`Resume` que competia com a execução.
- A `TTarefaParalela` criada pelo formulário usa `FreeOnTerminate`: ela se libera depois do `OnTerminate`, sem `Free` dentro do próprio evento.
- `OnTerminate`/`OnFim` avisam o formulário quando as tarefas terminam; os botões ficam desabilitados enquanto houver tarefas rodando.

## Como rodar

Abra `Thread.dproj` no Delphi (10.x ou mais novo) e execute (F9).

## Testes

A unit `un_tarefaParalela.pas` é testada com Free Pascal, sem Delphi. Pastas `tests/shim/` trazem substitutos mínimos de `Winapi.Windows`, `Vcl.ComCtrls`, `System.Classes` e `System.SyncObjs`.

Com FPC 3.2+ instalado (Linux, ou Windows com `fpc` no PATH):

```bash
bash tests/run_tests.sh
```

No Windows, sem Bash, execute o equivalente em PowerShell:

```powershell
.\tests\run_tests.ps1
```

Os testes cobrem: a thread criada suspensa não roda antes de iniciar, a barra chega a 100 em ordem (inclusive quando a thread principal demora a processar a fila), todas as atualizações da barra acontecem na thread principal, e `Terminate` interrompe a tarefa.

O formulário (`un_principal.pas`) depende da VCL e só é validado compilando no Delphi.

## CI

O workflow `.github/workflows/ci.yml` roda em todo push e pull request para `master`/`main`:

- **estrutura**: confere se cada `un_*.pas` está no `Thread.dpr` e se o `.dfm` existe.
- **testes-unitarios**: instala o FPC no Ubuntu e roda `tests/run_tests.sh`.
- **build-delphi**: compila `Thread.dpr` em Win32 e Win64 com o `dcc32`/`dcc64`. Roda só se a variável de repositório `DELPHI_RUNNER` for `true`, num runner self-hosted Windows com Delphi instalado e a variável `DELPHI_BDS` apontando para a pasta do RAD Studio (ex.: `C:\Program Files (x86)\Embarcadero\Studio\23.0`).

Para ativar o build Delphi: em *Settings → Actions → Runners*, registre um runner Windows com a label `delphi`, e em *Settings → Variables* crie `DELPHI_RUNNER=true` e `DELPHI_BDS=<caminho>`.

## Licença

Este projeto usa **licença dupla**. O texto completo está em [LICENSE](LICENSE).

- **Uso pessoal, educacional e não comercial:** livre, nos termos da licença MIT (mantenha o aviso de copyright).
- **Uso comercial:** exige licença comercial. Isso inclui usar em produto ou serviço comercial, vender acesso ou derivados, usar em atividades com fins lucrativos e implantar em empresas.

Contato para licença comercial: ma.polli@hotmail.com

## Validação atual

- Os testes da `TTarefaParalela` passaram localmente com **13 aprovados e 0 falhas** em 30/12/2026.
- O formulário e `un_tarefaPPL.pas` não são cobertos pelos testes FPC nem foram compilados nesta máquina.
- A instalação local do `dcc32` não aceita compilação pela linha de comando; o formulário VCL e a variante PPL devem ser validados pela IDE Delphi ou pelo runner Delphi da CI.
- O GIF da interface continua pendente. Ele deve ser uma gravação real feita pela IDE, não uma imagem simulada.
