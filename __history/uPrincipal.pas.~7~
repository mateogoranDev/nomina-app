unit uPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, System.UITypes,
  uReportes, uEmpleados, uCalculos, uConfig;

type
  TFormPrincipal = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);

  public
    // --- COMPONENTES DE INTERFAZ (públicos para acceso desde frmHistorico) ---
    ComboEmpleados: TComboBox;
    EditNuevoEmpleado: TEdit;
    BtnAgregarEmpleado: TButton;
    BtnEliminarEmpleado: TButton;

    ComboMes: TComboBox;
    ComboAnio: TComboBox;

    Edits: array[0..6] of TEdit;
    LabelCampos: array[0..6] of TLabel;

    LabelEmpleado: TLabel;
    LabelNuevoEmpleado: TLabel;
    LabelMes: TLabel;
    LabelAnio: TLabel;
    LabelTotal: TLabel;

    EditTotal: TEdit;

    BtnCalcular: TButton;
    BtnGuardar: TButton;
    BtnLimpiar: TButton;
    BtnImprimir: TButton;
    BtnVerHistorico: TButton;

    // --- MÓDULOS ---
    GestorEmpleados: TGestorEmpleados;

    // --- MÉTODOS DE INTERFAZ ---
    procedure CrearComponentes;
    procedure ConfigurarFormulario;
    procedure ActualizarListaEmpleados;
    procedure CargarTarifaEmpleadoSeleccionado;
    function ObtenerDatosFormulario: TDatosNomina;
    function ValidarCampos: Boolean;

    // --- EVENTOS DE INTERFAZ ---
    procedure BtnAgregarEmpleadoClick(Sender: TObject);
    procedure BtnEliminarEmpleadoClick(Sender: TObject);
    procedure BtnCalcularClick(Sender: TObject);
    procedure BtnGuardarClick(Sender: TObject);
    procedure BtnLimpiarClick(Sender: TObject);
    procedure BtnImprimirClick(Sender: TObject);
    procedure BtnVerHistoricoClick(Sender: TObject);
    procedure ComboEmpleadosChange(Sender: TObject);
    procedure EditKeyPress(Sender: TObject; var Key: Char);
    procedure EditChange(Sender: TObject);

  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.dfm}

uses
  System.IOUtils, frmHistorico;

// ====================================================
// INICIALIZACIÓN Y CONFIGURACIÓN
// ====================================================

procedure TFormPrincipal.FormCreate(Sender: TObject);
begin
  // Inicializar gestor de empleados
  GestorEmpleados := ObtenerGestorEmpleados;

  // Inicializar histórico
  ObtenerHistorico;

  // Crear interfaz
  CrearComponentes;
  ConfigurarFormulario;

  // Cargar datos
  ActualizarListaEmpleados;
end;

procedure TFormPrincipal.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Guardar empleados al cerrar
  if Assigned(GestorEmpleados) then
    GestorEmpleados.GuardarEnArchivo;
end;

procedure TFormPrincipal.FormDestroy(Sender: TObject);
begin
  // Los componentes se destruyen automáticamente
end;

// ====================================================
// CREACIÓN DE COMPONENTES
// ====================================================

procedure TFormPrincipal.CrearComponentes;
var
  I: Integer;
  YPos: Integer;
  NombresCampos: array[0..6] of string;
begin
  // Nombres de los campos
  NombresCampos[0] := 'Tarifa por hora (€):';
  NombresCampos[1] := 'Horas extra:';
  NombresCampos[2] := 'Comisiones (€):';
  NombresCampos[3] := 'Gratificación (€):';
  NombresCampos[4] := 'Locomoción (€):';
  NombresCampos[5] := 'Otros (€):';
  NombresCampos[6] := 'Deudas (€):';

  // ===== SECCIÓN EMPLEADOS =====
  LabelEmpleado := TLabel.Create(Self);
  with LabelEmpleado do
  begin
    Parent := Self;
    Left := 30;
    Top := 23;
    Caption := 'Empleado:';
  end;

  ComboEmpleados := TComboBox.Create(Self);
  with ComboEmpleados do
  begin
    Parent := Self;
    Left := 120;
    Top := 20;
    Width := 200;
    Height := 21;
    OnChange := ComboEmpleadosChange;
  end;

  LabelNuevoEmpleado := TLabel.Create(Self);
  with LabelNuevoEmpleado do
  begin
    Parent := Self;
    Left := 30;
    Top := 53;
    Caption := 'Nuevo empleado:';
  end;

  EditNuevoEmpleado := TEdit.Create(Self);
  with EditNuevoEmpleado do
  begin
    Parent := Self;
    Left := 120;
    Top := 50;
    Width := 200;
    Height := 21;
  end;

  BtnAgregarEmpleado := TButton.Create(Self);
  with BtnAgregarEmpleado do
  begin
    Parent := Self;
    Left := 330;
    Top := 48;
    Width := 100;
    Height := 25;
    Caption := 'Añadir';
    OnClick := BtnAgregarEmpleadoClick;
  end;

  BtnEliminarEmpleado := TButton.Create(Self);
  with BtnEliminarEmpleado do
  begin
    Parent := Self;
    Left := 330;
    Top := 18;
    Width := 100;
    Height := 25;
    Caption := 'Borrar';
    OnClick := BtnEliminarEmpleadoClick;
  end;

  // ===== SECCIÓN PERIODO =====
  LabelMes := TLabel.Create(Self);
  with LabelMes do
  begin
    Parent := Self;
    Left := 30;
    Top := 90;
    Caption := 'Mes:';
  end;

  ComboMes := TComboBox.Create(Self);
  with ComboMes do
  begin
    Parent := Self;
    Left := 120;
    Top := 87;
    Width := 120;
    Height := 21;
  end;

  LabelAnio := TLabel.Create(Self);
  with LabelAnio do
  begin
    Parent := Self;
    Left := 250;
    Top := 90;
    Caption := 'Año:';
  end;

  ComboAnio := TComboBox.Create(Self);
  with ComboAnio do
  begin
    Parent := Self;
    Left := 280;
    Top := 87;
    Width := 80;
    Height := 21;
  end;

  // ===== CAMPOS DE DATOS =====
  YPos := 130;
  for I := 0 to 6 do
  begin
    LabelCampos[I] := TLabel.Create(Self);
    with LabelCampos[I] do
    begin
      Parent := Self;
      Left := 30;
      Top := YPos;
      Caption := NombresCampos[I];
    end;

    Edits[I] := TEdit.Create(Self);
    with Edits[I] do
    begin
      Parent := Self;
      Left := 150;
      Top := YPos - 3;
      Width := 120;
      Height := 21;
      Text := '0';
      OnKeyPress := EditKeyPress;
      OnChange := EditChange;
      Tag := I;
    end;

    YPos := YPos + 30;
  end;

  // ===== SECCIÓN RESULTADO =====
  LabelTotal := TLabel.Create(Self);
  with LabelTotal do
  begin
    Parent := Self;
    Left := 30;
    Top := YPos + 10;
    Caption := 'Total a pagar:';
    Font.Style := [fsBold];
  end;

  EditTotal := TEdit.Create(Self);
  with EditTotal do
  begin
    Parent := Self;
    Left := 150;
    Top := YPos + 7;
    Width := 140;
    Height := 25;
    Text := '0';
    Font.Size := 10;
    Font.Style := [fsBold];
    Color := clInfoBk;
    ReadOnly := True;
  end;

  // ===== BOTONES PRINCIPALES =====
  YPos := YPos + 50;

  BtnCalcular := TButton.Create(Self);
  with BtnCalcular do
  begin
    Parent := Self;
    Left := 30;
    Top := YPos;
    Width := 120;
    Height := 40;
    Caption := 'CALCULAR';
    Font.Style := [fsBold];
    OnClick := BtnCalcularClick;
  end;

  BtnGuardar := TButton.Create(Self);
  with BtnGuardar do
  begin
    Parent := Self;
    Left := 160;
    Top := YPos;
    Width := 120;
    Height := 40;
    Caption := 'GUARDAR';
    Font.Style := [fsBold];
    Font.Color := clGreen;
    OnClick := BtnGuardarClick;
  end;

  BtnLimpiar := TButton.Create(Self);
  with BtnLimpiar do
  begin
    Parent := Self;
    Left := 290;
    Top := YPos;
    Width := 120;
    Height := 40;
    Caption := 'LIMPIAR';
    Font.Style := [fsBold];
    Font.Color := clRed;
    OnClick := BtnLimpiarClick;
  end;

  BtnImprimir := TButton.Create(Self);
  with BtnImprimir do
  begin
    Parent := Self;
    Left := 30;
    Top := YPos + 50;
    Width := 120;
    Height := 40;
    Caption := 'IMPRIMIR';
    Font.Style := [fsBold];
    Font.Color := clBlue;
    OnClick := BtnImprimirClick;
  end;

  // ===== BOTÓN VER HISTÓRICO =====
  BtnVerHistorico := TButton.Create(Self);
  with BtnVerHistorico do
  begin
    Parent := Self;
    Left := 160;
    Top := YPos + 50;
    Width := 120;
    Height := 40;
    Caption := 'VER HISTÓRICO';
    Font.Style := [fsBold];
    Font.Color := clPurple;
    OnClick := BtnVerHistoricoClick;
  end;
end;

procedure TFormPrincipal.ConfigurarFormulario;
var
  I: Integer;
begin
  Width := 460;
  Height := 650;
  Position := poScreenCenter;
  Caption := 'Calculadora de Nómina - Modular';

  // Configurar meses
  ComboMes.Items.Add('Enero');
  ComboMes.Items.Add('Febrero');
  ComboMes.Items.Add('Marzo');
  ComboMes.Items.Add('Abril');
  ComboMes.Items.Add('Mayo');
  ComboMes.Items.Add('Junio');
  ComboMes.Items.Add('Julio');
  ComboMes.Items.Add('Agosto');
  ComboMes.Items.Add('Septiembre');
  ComboMes.Items.Add('Octubre');
  ComboMes.Items.Add('Noviembre');
  ComboMes.Items.Add('Diciembre');
  ComboMes.ItemIndex := 0;

  // Configurar años
  for I := 2025 to 2032 do
    ComboAnio.Items.Add(IntToStr(I));
  ComboAnio.ItemIndex := 1;
end;

// ====================================================
// MÉTODOS AUXILIARES
// ====================================================

procedure TFormPrincipal.ActualizarListaEmpleados;
var
  ListaNombres: TStringList;
begin
  ComboEmpleados.Items.Clear;

  if Assigned(GestorEmpleados) then
  begin
    ListaNombres := GestorEmpleados.ObtenerListaNombres;
    try
      ComboEmpleados.Items.Assign(ListaNombres);
    finally
      ListaNombres.Free;
    end;

    if ComboEmpleados.Items.Count > 0 then
      ComboEmpleados.ItemIndex := 0;
  end;
end;

procedure TFormPrincipal.CargarTarifaEmpleadoSeleccionado;
var
  EmpleadoSeleccionado: string;
  Tarifa: Double;
begin
  if ComboEmpleados.ItemIndex >= 0 then
  begin
    EmpleadoSeleccionado := ComboEmpleados.Text;

    if Assigned(GestorEmpleados) then
    begin
      Tarifa := GestorEmpleados.ObtenerTarifaEmpleado(EmpleadoSeleccionado);
      if Tarifa > 0 then
        Edits[0].Text := FormatFloat('0.00', Tarifa);
    end;
  end;
end;

function TFormPrincipal.ObtenerDatosFormulario: TDatosNomina;
begin
  Result.Inicializar;

  // Información básica
  Result.Empleado := ComboEmpleados.Text;
  Result.Mes := ComboMes.Text;
  Result.Anio := ComboAnio.Text;

  // Datos numéricos
  Result.TarifaHora := StrToFloatDef(Edits[0].Text, 0);
  Result.HorasExtra := StrToFloatDef(Edits[1].Text, 0);
  Result.Comisiones := StrToFloatDef(Edits[2].Text, 0);
  Result.Gratificacion := StrToFloatDef(Edits[3].Text, 0);
  Result.Locomocion := StrToFloatDef(Edits[4].Text, 0);
  Result.Otros := StrToFloatDef(Edits[5].Text, 0);
  Result.Deudas := StrToFloatDef(Edits[6].Text, 0);
end;

function TFormPrincipal.ValidarCampos: Boolean;
var
  I: Integer;
  Valor: Double;  // Variable auxiliar
begin
  Result := True;

  // Validar empleado seleccionado
  if ComboEmpleados.Text = '' then
  begin
    ShowMessage('Selecciona un empleado primero');
    ComboEmpleados.SetFocus;
    Exit(False);
  end;

  // Validar campos numéricos
  for I := 0 to 6 do
  begin
    if not TryStrToFloat(Edits[I].Text, Valor) then  // ✅ Correcto
    begin
      ShowMessage('Error en ' + LabelCampos[I].Caption + #13#10 +
                  'Ingresa un número válido (ej: 10.50)');
      Edits[I].SetFocus;
      Edits[I].SelectAll;
      Exit(False);
    end;
  end;
end;

// ====================================================
// EVENTOS PRINCIPALES
// ====================================================

procedure TFormPrincipal.BtnAgregarEmpleadoClick(Sender: TObject);
var
  NuevoNombre: string;
  TarifaInicial: Double;
begin
  NuevoNombre := Trim(EditNuevoEmpleado.Text);

  if NuevoNombre = '' then
  begin
    ShowMessage('Escribe un nombre para el empleado');
    Exit;
  end;

  try
    TarifaInicial := StrToFloatDef(Edits[0].Text, 0);
    GestorEmpleados.AgregarEmpleado(NuevoNombre, TarifaInicial);

    EditNuevoEmpleado.Clear;
    ActualizarListaEmpleados;

    ComboEmpleados.ItemIndex := ComboEmpleados.Items.IndexOf(NuevoNombre);
    ShowMessage('✅ Empleado agregado: ' + NuevoNombre);

  except
    on E: Exception do
      ShowMessage('❌ Error: ' + E.Message);
  end;
end;

procedure TFormPrincipal.BtnEliminarEmpleadoClick(Sender: TObject);
var
  EmpleadoAEliminar: string;
begin
  if ComboEmpleados.ItemIndex < 0 then
  begin
    ShowMessage('No hay empleado seleccionado');
    Exit;
  end;

  EmpleadoAEliminar := ComboEmpleados.Text;

  if MessageDlg('¿Eliminar al empleado "' + EmpleadoAEliminar + '"?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    GestorEmpleados.EliminarEmpleado(EmpleadoAEliminar);
    ActualizarListaEmpleados;
    Edits[0].Text := '0';
    ShowMessage('✅ Empleado eliminado: ' + EmpleadoAEliminar);
  end;
end;

procedure TFormPrincipal.ComboEmpleadosChange(Sender: TObject);
begin
  CargarTarifaEmpleadoSeleccionado;
end;

procedure TFormPrincipal.BtnCalcularClick(Sender: TObject);
var
  Datos: TDatosNomina;
  Resultado: TResultadoCalculo;
begin
  if not ValidarCampos then
    Exit;

  Datos := ObtenerDatosFormulario;
  Resultado := TCalculadoraNomina.CalcularNomina(Datos);

  if not Resultado.EsValido then
  begin
    ShowMessage('❌ Error en cálculo:' + #13#10 + Resultado.MensajeError);
    Exit;
  end;

  EditTotal.Text := FormatFloat('€#,##0.00', Resultado.TotalNeto);
  ShowMessage(Resultado.ToStringDetallado);

  if Assigned(GestorEmpleados) and (Datos.TarifaHora > 0) then
  begin
    GestorEmpleados.ActualizarTarifa(Datos.Empleado, Datos.TarifaHora);
  end;
end;

procedure TFormPrincipal.BtnGuardarClick(Sender: TObject);
var
  Archivo: TStringList;
  Ruta: string;
  Datos: TDatosNomina;
  Resultado: TResultadoCalculo;
  Respuesta: Integer;
begin
  if not ValidarCampos then
    Exit;

  Datos := ObtenerDatosFormulario;
  Resultado := TCalculadoraNomina.CalcularNomina(Datos);

  if not Resultado.EsValido then
  begin
    ShowMessage('❌ No se puede guardar: ' + Resultado.MensajeError);
    Exit;
  end;

  // ===== NUEVO: Verificar si ya existe nómina para este empleado/mes/año =====
  if ObtenerHistorico.ExisteNomina(Datos.Empleado, Datos.Mes, Datos.Anio) then
  begin
    Respuesta := MessageDlg(
      '⚠️ Ya existe una nómina para ' + Datos.Empleado + ' en ' +
      Datos.Mes + ' ' + Datos.Anio + #13#10 +
      '¿Deseas sobrescribirla?',
      mtWarning, mbYesNo, 0);

    if Respuesta = mrNo then
    begin
      ShowMessage('Operación cancelada. La nómina no se ha guardado.');
      Exit;
    end;
  end;

  try
    Archivo := TStringList.Create;
    try
      Ruta := ExtractFilePath(ParamStr(0)) + 'nominas.txt';

      if FileExists(Ruta) then
        Archivo.LoadFromFile(Ruta);

      Archivo.Add('================================');
      Archivo.Add('NÓMINA GUARDADA: ' + DateTimeToStr(Now));
      Archivo.Add('Empleado: ' + Datos.Empleado);
      Archivo.Add('Período: ' + Datos.Mes + ' ' + Datos.Anio);
      Archivo.Add('Tarifa: €' + FormatFloat('0.00', Datos.TarifaHora));
      Archivo.Add('Horas extra: ' + FormatFloat('0.0', Datos.HorasExtra));
      Archivo.Add('Total: €' + FormatFloat('0.00', Resultado.TotalNeto));
      Archivo.Add('');

      Archivo.SaveToFile(Ruta);

      // Guardar en BD histórica
      ObtenerHistorico.GuardarNomina(Datos, Resultado.TotalNeto);

      ShowMessage('✅ Nómina guardada exitosamente');

    finally
      Archivo.Free;
    end;
  except
    on E: Exception do
      ShowMessage('❌ Error al guardar: ' + E.Message);
  end;
end;




procedure TFormPrincipal.BtnLimpiarClick(Sender: TObject);
var
  I: Integer;
begin
  if MessageDlg('¿Limpiar todos los campos numéricos?',
                mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    for I := 0 to 6 do
      Edits[I].Text := '0';

    EditTotal.Text := '0';
    EditNuevoEmpleado.Clear;
    ShowMessage('Campos limpios');
  end;
end;

procedure TFormPrincipal.BtnImprimirClick(Sender: TObject);
var
  Reporte: TReporteNomina;
  Datos: TDatosNomina;
  Resultado: TResultadoCalculo;
begin
  if not ValidarCampos then
    Exit;

  Datos := ObtenerDatosFormulario;
  Resultado := TCalculadoraNomina.CalcularNomina(Datos);

  if not Resultado.EsValido then
  begin
    ShowMessage('❌ No se puede imprimir: ' + Resultado.MensajeError);
    Exit;
  end;

  Reporte := TGeneradorReportes.CrearReporteNomina(
    Datos.Empleado, Datos.Mes, Datos.Anio,
    Datos.TarifaHora, Datos.HorasExtra, Datos.Comisiones,
    Datos.Gratificacion, Datos.Locomocion, Datos.Otros,
    Datos.Deudas, Resultado.TotalNeto
  );

  try
    case MessageDlg('¿Quiéres imprimir el informe?',
           mtCustom, [mbYes, mbNo, mbCancel], 0) of
      mrYes:    Reporte.ImprimirReporte;
      mrNo:     Reporte.AbrirEnNavegador;
      mrCancel: ShowMessage(Reporte.GenerarReporteTexto);
    end;
  finally
    Reporte.Free;
  end;
end;

procedure TFormPrincipal.BtnVerHistoricoClick(Sender: TObject);
var
  FormHistorico: TFormHistorico;
begin
  Application.CreateForm(TFormHistorico, FormHistorico);
  try
    FormHistorico.ShowModal;
  finally
    FormHistorico.Free;
  end;
end;

procedure TFormPrincipal.EditKeyPress(Sender: TObject; var Key: Char);
begin
  // Permitir números, coma y tecla de borrar
  if not (CharInSet(Key, ['0'..'9', ',', #8])) then
  begin
    // Si es un punto (tanto del teclado normal como del numérico)
    if Key = '.' then
      Key := ','      // Convertir punto a coma
    else
      Key := #0;      // Cualquier otra tecla, ignorar
  end
  else if Key = ',' then
  begin
    // Si ya hay una coma, no permitir otra
    if Pos(',', (Sender as TEdit).Text) > 0 then
      Key := #0;
  end;
end;

procedure TFormPrincipal.EditChange(Sender: TObject);
begin
  if EditTotal.Text <> '0' then
    EditTotal.Text := '0';
end;

end.
