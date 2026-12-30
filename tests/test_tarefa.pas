program test_tarefa;

{$mode delphi}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  SysUtils, Classes, Vcl.ComCtrls, un_tarefaParalela;

type
  TOuvinte = class
  public
    Terminou: Boolean;
    Barra: TProgressBar;
    Erro: string;
    procedure AoTerminar(Sender: TObject);
    procedure AoProgresso(Sender: TObject; Posicao: Integer);
    procedure AoErro(Sender: TObject; const Mensagem: string);
  end;

var
  Falhas: Integer = 0;
  Aprovados: Integer = 0;

procedure Verifica(Condicao: Boolean; const Descricao: string);
begin
  if Condicao then
  begin
    Inc(Aprovados);
    WriteLn('[OK]   ', Descricao);
  end
  else
  begin
    Inc(Falhas);
    WriteLn('[FALHA] ', Descricao);
  end;
end;

procedure TOuvinte.AoTerminar(Sender: TObject);
begin
  Terminou := True;
end;

procedure TOuvinte.AoProgresso(Sender: TObject; Posicao: Integer);
begin
  Barra.Position := Posicao;
end;

procedure TOuvinte.AoErro(Sender: TObject; const Mensagem: string);
begin
  Erro := Mensagem;
end;

{ Processa mensagens da thread principal ate a tarefa terminar ou estourar o tempo }
function EsperaTermino(Ouvinte: TOuvinte; LimiteMs: Integer): Boolean;
var
  Fim: TDateTime;
begin
  Fim := Now + (LimiteMs / (24 * 60 * 60 * 1000));
  while (Now < Fim) and not Ouvinte.Terminou do
    CheckSynchronize(10);
  Result := Ouvinte.Terminou;
end;

{ Processa mensagens da thread principal ate a barra registrar N atualizacoes }
function EsperaAtualizacoes(Quantidade, LimiteMs: Integer): Boolean;
var
  Fim: TDateTime;
begin
  Fim := Now + (LimiteMs / (24 * 60 * 60 * 1000));
  while (Now < Fim) and (Length(AtualizacoesPosition) < Quantidade) do
    CheckSynchronize(10);
  Result := Length(AtualizacoesPosition) >= Quantidade;
end;

procedure ZeraRegistros;
begin
  SetLength(AtualizacoesPosition, 0);
  AtualizacoesForaDaPrincipal := 0;
end;

var
  Barra: TProgressBar;
  Task: TTarefaParalela;
  Ouvinte: TOuvinte;
  i: Integer;
  Ordenado: Boolean;
begin
  { Teste 1: thread criada suspensa nao executa antes de Start }
  ZeraRegistros;
  Barra := TProgressBar.Create;
  Ouvinte := TOuvinte.Create;
  Ouvinte.Barra := Barra;
  Task := TTarefaParalela.Create;
  Task.OnTerminate := Ouvinte.AoTerminar;
  Task.OnProgresso := Ouvinte.AoProgresso;
  Task.OnErro := Ouvinte.AoErro;
  Sleep(60);
  Verifica(Length(AtualizacoesPosition) = 0, 'Create(True) nao executa antes de Start');
  Task.Start;

  { Teste 2: execucao completa }
  Verifica(EsperaTermino(Ouvinte, 10000),
    'thread termina dentro do tempo limite');
  Verifica(Length(AtualizacoesPosition) = 100, 'recebe 100 atualizacoes');
  Ordenado := True;
  for i := 0 to High(AtualizacoesPosition) do
    if AtualizacoesPosition[i] <> i + 1 then
      Ordenado := False;
  Verifica(Ordenado, 'valores vao de 1 a 100 em ordem');
  Verifica(AtualizacoesForaDaPrincipal = 0, 'nenhuma atualizacao da VCL fora da thread principal');
  Verifica(Barra.Position = 100, 'barra termina em 100');
  Task.Free;
  Barra.Free;

  { Teste 3: Terminate interrompe a tarefa no meio }
  ZeraRegistros;
  Barra := TProgressBar.Create;
  Ouvinte.Terminou := False;
  Ouvinte.Barra := Barra;
  Task := TTarefaParalela.Create;
  Task.OnTerminate := Ouvinte.AoTerminar;
  Task.OnProgresso := Ouvinte.AoProgresso;
  Task.Start;
  EsperaAtualizacoes(10, 5000);
  Task.Terminate;
  Verifica(EsperaTermino(Ouvinte, 5000),
    'tarefa interrompida termina e dispara OnTerminate');
  Verifica((Length(AtualizacoesPosition) >= 10) and (Length(AtualizacoesPosition) < 100),
    'Terminate para a tarefa antes de chegar em 100');
  Task.Free;
  Barra.Free;

  { Teste 4: exceção é capturada e notificada sem derrubar o processo }
  ZeraRegistros;
  Barra := TProgressBar.Create;
  Ouvinte.Barra := Barra;
  Ouvinte.Terminou := False;
  Ouvinte.Erro := '';
  Task := TTarefaParalela.Create;
  Task.OnTerminate := Ouvinte.AoTerminar;
  Task.OnProgresso := Ouvinte.AoProgresso;
  Task.OnErro := Ouvinte.AoErro;
  Task.ConfiguraFalhaParaTeste(3);
  Task.Start;
  Verifica(EsperaTermino(Ouvinte, 5000), 'tarefa com falha termina normalmente');
  CheckSynchronize(100);
  Verifica(Pos('Falha simulada', Ouvinte.Erro) > 0,
    'exceção é entregue na thread principal');
  Verifica(Length(AtualizacoesPosition) = 2, 'progresso para antes da falha');
  Task.Free;
  Barra.Free;

  { Teste 5: a thread principal ocupada não altera o valor de cada atualização }
  ZeraRegistros;
  Barra := TProgressBar.Create;
  Ouvinte.Barra := Barra;
  Ouvinte.Terminou := False;
  Task := TTarefaParalela.Create;
  Task.OnTerminate := Ouvinte.AoTerminar;
  Task.OnProgresso := Ouvinte.AoProgresso;
  Task.Start;
  Sleep(300); { acumula callbacks na fila antes de entregá-los }
  Verifica(EsperaTermino(Ouvinte, 10000), 'tarefa com entrega atrasada termina');
  Ordenado := Length(AtualizacoesPosition) = 100;
  for i := 0 to High(AtualizacoesPosition) do
    if AtualizacoesPosition[i] <> i + 1 then
      Ordenado := False;
  Verifica(Ordenado, 'entrega atrasada mantém os valores de 1 a 100');
  Task.Free;
  Barra.Free;

  Ouvinte.Free;
  WriteLn;
  WriteLn(Format('Resultado: %d aprovados, %d falhas', [Aprovados, Falhas]));
  if Falhas > 0 then
    Halt(1);
end.
