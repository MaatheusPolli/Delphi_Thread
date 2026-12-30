unit un_tarefaParalela;

interface

uses
  System.Classes;

type
  TProgressoTarefaEvent = procedure(Sender: TObject; Posicao: Integer) of object;
  TErroTarefaEvent = procedure(Sender: TObject; const Mensagem: string) of object;

  { Trabalho sem dependência de VCL. Os eventos são sempre chamados na thread principal. }
  TTarefaParalela = class(TThread)
  private
    FMensagemErro: string;
    FFalharNaPosicao: Integer;
    FOnProgresso: TProgressoTarefaEvent;
    FOnErro: TErroTarefaEvent;
{$IFDEF FPC}
    FPosicaoEntregue: Integer; { usado só pela thread principal }
    procedure NotificaProgresso;
{$ENDIF}
    procedure EnfileiraProgresso(APosicao: Integer);
    procedure NotificaErro;
  protected
    { Código executado pela thread. Verifique Terminated para encerrar cedo. }
    procedure Execute; override;
  public
    constructor Create;
    procedure ConfiguraFalhaParaTeste(APosicao: Integer);
    property OnProgresso: TProgressoTarefaEvent read FOnProgresso write FOnProgresso;
    property OnErro: TErroTarefaEvent read FOnErro write FOnErro;
  end;

implementation

{ TTarefaParalela }

uses
  SysUtils;

constructor TTarefaParalela.Create;
begin
  inherited Create(True);
  FreeOnTerminate := False;
  Priority := tpNormal;
end;

procedure TTarefaParalela.ConfiguraFalhaParaTeste(APosicao: Integer);
begin
  FFalharNaPosicao := APosicao;
end;

procedure TTarefaParalela.EnfileiraProgresso(APosicao: Integer);
begin
{$IFDEF FPC}
  { O adaptador de testes FPC não suporta o overload anônimo de Queue. }
  TThread.Queue(Self, NotificaProgresso);
{$ELSE}
  { APosicao pertence a esta chamada, evitando que callbacks atrasados leiam
    um valor já alterado pela próxima iteração. }
  TThread.Queue(Self,
    procedure
    begin
      if Assigned(FOnProgresso) then
        FOnProgresso(Self, APosicao);
    end);
{$ENDIF}
end;

{$IFDEF FPC}
procedure TTarefaParalela.NotificaProgresso;
begin
  { A fila é FIFO e cada posição, de 1 em diante, é enfileirada uma única vez:
    contar as entregas evita ler um valor que a thread já alterou. }
  Inc(FPosicaoEntregue);
  if Assigned(FOnProgresso) then
    FOnProgresso(Self, FPosicaoEntregue);
end;
{$ENDIF}

procedure TTarefaParalela.NotificaErro;
begin
  if Assigned(FOnErro) then
    FOnErro(Self, FMensagemErro);
end;

procedure TTarefaParalela.Execute;
var
  i: Integer;
begin
  try
    for i := 1 to 100 do
    begin
      if Terminated then
        Exit;

      if (FFalharNaPosicao > 0) and (i = FFalharNaPosicao) then
        raise Exception.CreateFmt('Falha simulada na posição %d.', [i]);

      { Queue faz a entrega na thread principal sem tocar na VCL aqui. }
      EnfileiraProgresso(i);
      Sleep(25);
    end;
  except
    on E: Exception do
    begin
      FMensagemErro := E.Message;
      { A exceção precisa ser entregue antes do término, para não se perder caso
        a instância seja liberada pelo formulário no OnTerminate. }
      Synchronize(NotificaErro);
    end;
  end;
end;

end.
