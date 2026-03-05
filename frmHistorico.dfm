object FormHistorico: TFormHistorico
  Left = 0
  Top = 0
  Caption = 'Hist'#243'rico de N'#243'minas'
  ClientHeight = 400
  ClientWidth = 800
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  object PanelTop: TPanel
    Left = 0
    Top = 0
    Width = 800
    Height = 57
    Align = alTop
    TabOrder = 0
    object LabelFiltro: TLabel
      Left = 16
      Top = 20
      Width = 62
      Height = 13
      Caption = 'Filtrar por:'
    end
    object ComboEmpleados: TComboBox
      Left = 84
      Top = 17
      Width = 145
      Height = 21
      Style = csDropDownList
      TabOrder = 0
    end
    object BtnFiltrar: TButton
      Left = 235
      Top = 15
      Width = 75
      Height = 25
      Caption = 'Filtrar'
      TabOrder = 1
      OnClick = BtnFiltrarClick
    end
    object BtnVerTodos: TButton
      Left = 316
      Top = 15
      Width = 75
      Height = 25
      Caption = 'Ver Todos'
      TabOrder = 2
      OnClick = BtnVerTodosClick
    end
    object LabelTotal: TLabel
      Left = 600
      Top = 20
      Width = 72
      Height = 13
      Caption = 'Total periodo:'
    end
    object EditTotalPeriodo: TEdit
      Left = 678
      Top = 17
      Width = 105
      Height = 21
      ReadOnly = True
      TabOrder = 3
    end
  end
  object PanelBottom: TPanel
    Left = 0
    Top = 343
    Width = 800
    Height = 57
    Align = alBottom
    TabOrder = 1
    object BtnCargarNomina: TButton
      Left = 16
      Top = 16
      Width = 105
      Height = 25
      Caption = 'Cargar N'#243'mina'
      TabOrder = 0
      OnClick = BtnCargarNominaClick
    end
    object BtnEliminar: TButton
      Left = 127
      Top = 16
      Width = 75
      Height = 25
      Caption = 'Eliminar'
      TabOrder = 1
      OnClick = BtnEliminarClick
    end
    object BtnCerrar: TButton
      Left = 208
      Top = 16
      Width = 75
      Height = 25
      Caption = 'Cerrar'
      TabOrder = 2
      OnClick = BtnCerrarClick
    end
  end
  object DBGrid1: TDBGrid
    Left = 0
    Top = 57
    Width = 800
    Height = 286
    Align = alClient
    DataSource = DataSource1
    TabOrder = 2
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -11
    TitleFont.Name = 'Tahoma'
    TitleFont.Style = []
    OnDblClick = DBGrid1DblClick
    Columns = <
      item
        Expanded = False
        FieldName = 'fecha_guardado'
        Title.Caption = 'Fecha'
        Width = 120
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'empleado'
        Title.Caption = 'Empleado'
        Width = 150
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'mes'
        Title.Caption = 'Mes'
        Width = 80
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'anio'
        Title.Caption = 'A'#241'o'
        Width = 50
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'total_neto'
        Title.Caption = 'Total'
        Width = 100
        Visible = True
      end>
  end
  object DataSource1: TDataSource
    Left = 352
    Top = 184
  end
end