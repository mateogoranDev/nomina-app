unit uConfig;

interface

uses
  System.IniFiles, System.SysUtils, System.Classes;

type
  TConfiguracion = class
  private
    FIniFile: TIniFile;
    FUltimaTarifaHora: Double;
    FListaEmpleados: TStringList;
    function GetIniFilePath: string;

  public
    constructor Create;
    destructor Destroy; override;

    // Propiedades
    property UltimaTarifaHora: Double read FUltimaTarifaHora write FUltimaTarifaHora;

    // Métodos
    procedure GuardarConfiguracion;
    procedure CargarConfiguracion;
    procedure AgregarEmpleado(Nombre: string);
    function ObtenerSiguienteEmpleado(EmpleadoActual: string): string;
    procedure GuardarTarifaEmpleado(Empleado: string; Tarifa: Double);
    function ObtenerTarifaEmpleado(Empleado: string): Double;
  end;

// Función global para obtener instancia única
function Config: TConfiguracion;

implementation

var
  ConfigGlobal: TConfiguracion = nil;

constructor TConfiguracion.Create;
begin
  FIniFile := TIniFile.Create(GetIniFilePath);
  FListaEmpleados := TStringList.Create;
  FListaEmpleados.Sorted := True;
  FListaEmpleados.Duplicates := dupIgnore;
  CargarConfiguracion;
end;

destructor TConfiguracion.Destroy;
begin
  GuardarConfiguracion;
  FListaEmpleados.Free;
  FIniFile.Free;
  inherited;
end;

function TConfiguracion.GetIniFilePath: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + 'config_nominas.ini';
end;

procedure TConfiguracion.GuardarConfiguracion;
begin
  FIniFile.WriteFloat('General', 'UltimaTarifaHora', FUltimaTarifaHora);
  FIniFile.WriteString('Empleados', 'Lista', FListaEmpleados.CommaText);
end;

procedure TConfiguracion.CargarConfiguracion;
var
  ListaStr: string;
begin
  FUltimaTarifaHora := FIniFile.ReadFloat('General', 'UltimaTarifaHora', 0);

  // Cargar lista de empleados
  ListaStr := FIniFile.ReadString('Empleados', 'Lista', '');
  if ListaStr <> '' then
    FListaEmpleados.CommaText := ListaStr;
end;

procedure TConfiguracion.AgregarEmpleado(Nombre: string);
begin
  if (Nombre <> '') and (FListaEmpleados.IndexOf(Nombre) = -1) then
  begin
    FListaEmpleados.Add(Nombre);
    GuardarConfiguracion;
  end;
end;

function TConfiguracion.ObtenerSiguienteEmpleado(EmpleadoActual: string): string;
var
  IndiceActual, IndiceSiguiente: Integer;
begin
  Result := '';

  if FListaEmpleados.Count = 0 then
    Exit;

  // Buscar empleado actual
  IndiceActual := FListaEmpleados.IndexOf(EmpleadoActual);

  // Si no existe o es el último, tomar el primero
  if (IndiceActual = -1) or (IndiceActual = FListaEmpleados.Count - 1) then
    Result := FListaEmpleados[0]
  else
    Result := FListaEmpleados[IndiceActual + 1];
end;

procedure TConfiguracion.GuardarTarifaEmpleado(Empleado: string; Tarifa: Double);
begin
  FIniFile.WriteFloat('Tarifas', Empleado, Tarifa);
  FUltimaTarifaHora := Tarifa;
  GuardarConfiguracion;
end;

function TConfiguracion.ObtenerTarifaEmpleado(Empleado: string): Double;
begin
  // Primero intentar obtener la tarifa específica del empleado
  Result := FIniFile.ReadFloat('Tarifas', Empleado, 0);

  // Si no tiene tarifa específica, usar la última general
  if Result = 0 then
    Result := FUltimaTarifaHora;
end;

function Config: TConfiguracion;
begin
  if ConfigGlobal = nil then
    ConfigGlobal := TConfiguracion.Create;
  Result := ConfigGlobal;
end;

initialization

finalization
  if ConfigGlobal <> nil then
    ConfigGlobal.Free;

end.
