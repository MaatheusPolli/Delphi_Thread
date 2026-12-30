unit un_tarefaPPL;

interface

uses
  System.Classes, System.Threading, System.SyncObjs;

type
  TProgressoPPLEvent = procedure(Sender: TObject; Posicao: Integer) of object;
  TErroPPLEvent = procedure(Sender: TObject; const Mensagem: string) of object;
  TFimPPLEvent = procedure(Sender: TObject) of object;

  { Variante PPL: o cálculo roda em TTask e a UI recebe somente callbacks enfileirados. }
  TTarefaPPL = class
  private
    FTask: ITask;
    FCancelada: Int64; { TInterlocked.Read do Delphi só aceita Int64 }
    FMensagemErro: string;
    FOnProgresso: TProgressoPPLEvent;
    FOnErro: TErroPPLEvent;
    FOnFim: TFimPPLEvent;
    procedure EnfileiraProgresso(APosicao: Integer);
    procedure NotificaErro;
    procedure NotificaFim;
  public
    procedure Start;
    procedure Cancelar;
    property OnProgresso: TProgressoPPLEvent read FOnProgresso write FOnProgresso;
    property OnErro: TErroPPLEvent read FOnErro write FOnErro;
    property OnFim: TFimPPLEvent read FOnFim write FOnFim;
  end;

implementation

uses
  System.SysUtils;

procedure TTarefaPPL.EnfileiraProgresso(APosicao: Integer);
begin
  TThread.Queue(nil,
    procedure
    begin
      if Assigned(FOnProgresso) and (TInterlocked.Read(FCancelada) = 0) then
        FOnProgresso(Self, APosicao);
    end);
end;

procedure TTarefaPPL.NotificaErro;
begin
  if Assigned(FOnErro) then
    FOnErro(Self, FMensagemErro);
end;

procedure TTarefaPPL.NotificaFim;
begin
  if Assigned(FOnFim) then
    FOnFim(Self);
end;

procedure TTarefaPPL.Start;
begin
  TInterlocked.Exchange(FCancelada, 0);
  FTask := TTask.Run(
    procedure
    var
      I: Integer;
    begin
      try
        try
          for I := 1 to 100 do
          begin
            if TInterlocked.Read(FCancelada) <> 0 then
              Exit;
            EnfileiraProgresso(I);
            Sleep(25);
          end;
        except
          on E: Exception do
          begin
            FMensagemErro := E.Message;
            TThread.Queue(nil, NotificaErro);
          end;
        end;
      finally
        { Mesmo no cancelamento, devolve o controle ao formulário. }
        TThread.Queue(nil, NotificaFim);
      end;
    end);
end;

procedure TTarefaPPL.Cancelar;
begin
  TInterlocked.Exchange(FCancelada, 1);
  if Assigned(FTask) then
    FTask.Cancel;
end;

end.
