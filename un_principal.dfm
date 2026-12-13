object frm_principal: Tfrm_principal
  Left = 0
  Top = 0
  Caption = 'TThread e PPL: certo vs. errado'
  ClientHeight = 330
  ClientWidth = 600
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OldCreateOrder = False
  OnCloseQuery = FormCloseQuery
  Position = poScreenCenter
  PixelsPerInch = 96
  TextHeight = 13
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 600
    Height = 330
    ActivePage = tabExecucao
    Align = alClient
    TabOrder = 0
    object tabExecucao: TTabSheet
      Caption = 'Execução'
      object pnlGeral: TPanel
        Left = 0
        Top = 0
        Width = 592
        Height = 302
        Align = alClient
        TabOrder = 0
        object lblBarra1: TLabel
          Left = 16
          Top = 16
          Width = 148
          Height = 13
          Caption = 'Barra 1 - TThread + Queue'
        end
        object ProgressBar1: TProgressBar
          Left = 16
          Top = 35
          Width = 560
          Height = 32
          TabOrder = 0
        end
        object lblBarra2: TLabel
          Left = 16
          Top = 87
          Width = 120
          Height = 13
          Caption = 'Barra 2 - PPL / TTask'
        end
        object ProgressBar2: TProgressBar
          Left = 16
          Top = 106
          Width = 560
          Height = 32
          TabOrder = 1
        end
        object btnBarra1: TButton
          Left = 16
          Top = 168
          Width = 105
          Height = 33
          Caption = 'Rodar TThread'
          TabOrder = 2
          OnClick = btnBarra1Click
        end
        object BtnBarra2: TButton
          Left = 132
          Top = 168
          Width = 96
          Height = 33
          Caption = 'Rodar TTask'
          TabOrder = 3
          OnClick = BtnBarra2Click
        end
        object btnIniciaTodasBarras: TButton
          Left = 239
          Top = 168
          Width = 120
          Height = 33
          Caption = 'Rodar ambas'
          TabOrder = 4
          OnClick = btnIniciaTodasBarrasClick
        end
        object btnCancelar: TButton
          Left = 370
          Top = 168
          Width = 90
          Height = 33
          Caption = 'Cancelar'
          Enabled = False
          TabOrder = 5
          OnClick = btnCancelarClick
        end
        object btnMsgTela: TButton
          Left = 16
          Top = 222
          Width = 220
          Height = 33
          Caption = 'Testar resposta da interface'
          TabOrder = 6
          OnClick = btnMsgTelaClick
        end
      end
    end
    object tabErradoCerto: TTabSheet
      Caption = 'Errado vs. Certo'
      ImageIndex = 1
      object memoComparativo: TMemo
        Left = 0
        Top = 0
        Width = 592
        Height = 302
        Align = alClient
        Color = clBtnFace
        Lines.Strings = (
          'ERRADO'
          '  // dentro de Execute:'
          '  ProgressBar1.Position := I;  // acessa VCL fora da thread principal'
          ''
          'CERTO — TThread'
          '  FPosicao := I;'
          '  TThread.Queue(Self, NotificaProgresso);'
          '  // o formulário atualiza a barra em ProgressoThread'
          ''
          'CERTO — PPL'
          '  TTask.Run(procedure begin ... TThread.Queue(nil, NotificaProgresso) end);'
          ''
          'Cancelar é cooperativo: a tarefa testa sua flag de cancelamento.'
          'Exceções são capturadas no trabalho e exibidas pela thread principal.')
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 0
      end
    end
  end
end
