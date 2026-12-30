unit un_principal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.StdCtrls, un_tarefaParalela, un_tarefaPPL;

type
  Tfrm_principal = class(TForm)
    pnlGeral: TPanel;
    ProgressBar1: TProgressBar;
    ProgressBar2: TProgressBar;
    btnBarra1: TButton;
    BtnBarra2: TButton;
    lblBarra2: TLabel;
    lblBarra1: TLabel;
    btnMsgTela: TButton;
    btnIniciaTodasBarras: TButton;
    btnCancelar: TButton;
    PageControl1: TPageControl;
    tabExecucao: TTabSheet;
    tabErradoCerto: TTabSheet;
    memoComparativo: TMemo;
    procedure btnMsgTelaClick(Sender: TObject);
    procedure btnBarra1Click(Sender: TObject);
    procedure BtnBarra2Click(Sender: TObject);
    procedure btnIniciaTodasBarrasClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    FTarefasAtivas: Integer;
    FTarefaThread: TTarefaParalela;
    FTarefaPPL: TTarefaPPL;
    procedure IniciaTarefaThread(Barra: TProgressBar; Lbl: TLabel);
    procedure IniciaTarefaPPL(Barra: TProgressBar; Lbl: TLabel);
    procedure ProgressoThread(Sender: TObject; Posicao: Integer);
    procedure ProgressoPPL(Sender: TObject; Posicao: Integer);
    procedure ErroTarefa(Sender: TObject; const Mensagem: string);
    procedure TarefaTerminou(Sender: TObject);
    procedure TarefaPPLTerminou(Sender: TObject);
    procedure AtualizaBotoes;
  end;

var
  frm_principal: Tfrm_principal;

implementation

{$R *.dfm}

procedure Tfrm_principal.IniciaTarefaThread(Barra: TProgressBar; Lbl: TLabel);
begin
  FTarefaThread := TTarefaParalela.Create;
  FTarefaThread.OnProgresso := ProgressoThread;
  FTarefaThread.OnErro := ErroTarefa;
  FTarefaThread.OnTerminate := TarefaTerminou;
  { A própria thread se libera depois do OnTerminate. Chamar Free dentro desse
    evento faria a thread principal esperar uma thread que está esperando por ela. }
  FTarefaThread.FreeOnTerminate := True;
  Lbl.Caption := 'Barra TThread - inicializada!';
  Barra.Position := 0;
  Inc(FTarefasAtivas);
  AtualizaBotoes;
  FTarefaThread.Start;
end;

procedure Tfrm_principal.IniciaTarefaPPL(Barra: TProgressBar; Lbl: TLabel);
begin
  FTarefaPPL := TTarefaPPL.Create;
  FTarefaPPL.OnProgresso := ProgressoPPL;
  FTarefaPPL.OnErro := ErroTarefa;
  FTarefaPPL.OnFim := TarefaPPLTerminou;
  Lbl.Caption := 'Barra PPL - TTask inicializada!';
  Barra.Position := 0;
  Inc(FTarefasAtivas);
  AtualizaBotoes;
  FTarefaPPL.Start;
end;

procedure Tfrm_principal.ProgressoThread(Sender: TObject; Posicao: Integer);
begin
  ProgressBar1.Position := Posicao;
end;

procedure Tfrm_principal.ProgressoPPL(Sender: TObject; Posicao: Integer);
begin
  ProgressBar2.Position := Posicao;
end;

procedure Tfrm_principal.ErroTarefa(Sender: TObject; const Mensagem: string);
begin
  MessageDlg('A tarefa foi interrompida: ' + Mensagem, mtError, [mbOK], 0);
end;

procedure Tfrm_principal.TarefaTerminou(Sender: TObject);
begin
  Dec(FTarefasAtivas);
  FTarefaThread := nil;
  AtualizaBotoes;
end;

procedure Tfrm_principal.TarefaPPLTerminou(Sender: TObject);
begin
  Dec(FTarefasAtivas);
  FreeAndNil(FTarefaPPL);
  AtualizaBotoes;
end;

procedure Tfrm_principal.AtualizaBotoes;
begin
  btnBarra1.Enabled := FTarefasAtivas = 0;
  BtnBarra2.Enabled := FTarefasAtivas = 0;
  btnIniciaTodasBarras.Enabled := FTarefasAtivas = 0;
  btnCancelar.Enabled := FTarefasAtivas > 0;
end;

procedure Tfrm_principal.btnBarra1Click(Sender: TObject);
begin
  IniciaTarefaThread(ProgressBar1, lblBarra1);
end;

procedure Tfrm_principal.BtnBarra2Click(Sender: TObject);
begin
  IniciaTarefaPPL(ProgressBar2, lblBarra2);
end;

procedure Tfrm_principal.btnIniciaTodasBarrasClick(Sender: TObject);
begin
  IniciaTarefaThread(ProgressBar1, lblBarra1);
  IniciaTarefaPPL(ProgressBar2, lblBarra2);
end;

procedure Tfrm_principal.btnCancelarClick(Sender: TObject);
begin
  if Assigned(FTarefaThread) then
    FTarefaThread.Terminate;
  if Assigned(FTarefaPPL) then
    FTarefaPPL.Cancelar;
  btnCancelar.Enabled := False;
end;

procedure Tfrm_principal.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if FTarefasAtivas > 0 then
    btnCancelarClick(nil);
  CanClose := FTarefasAtivas = 0;
  if not CanClose then
    MessageDlg('Cancelamento solicitado. Aguarde as tarefas terminarem e feche novamente.',
      mtInformation, [mbOK], 0);
end;

procedure Tfrm_principal.btnMsgTelaClick(Sender: TObject);
begin
  ShowMessage('A interface continua respondendo enquanto as tarefas processam.');
end;

end.
