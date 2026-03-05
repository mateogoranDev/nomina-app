unit uEmpleados;

interface

uses
  System.Classes, System.SysUtils, System.Generics.Collections;

type
  // Clase para un empleado individual
  TEmpleado = class
  private
    FNombre: string;
    FTarifaHora: Double;
    FActivo: Boolean;
    FFechaCreacion: TDateTime;
  public
    constructor Create(ANombre: string; ATarifaHora: Double = 0);

    // Propiedades
    property Nombre: string read FNombre write FNombre;
    property TarifaHora: Double read FTarifaHora write FTarifaHora;
    property Activo: Boolean read FActivo write FActivo;
    property FechaCreacion: TDateTime read FFechaCreacion;

    // Métodos
    function ToString: string; override;
    function EsValido: Boolean;
  end;

  // Gestor de todos los empleados
  TGestorEmpleados = class
  private
    FEmpleados: TObjectList<TEmpleado>;
    FArchivoEmpleados: string;

    function GetCount: Integer;
    function GetEmpleado(Index: Integer): TEmpleado;
    function GetEmpleadoPorNombre(Nombre: string): TEmpleado;

  public
    constructor Create;
    destructor Destroy; override;

    // Propiedades
    property Count: Integer read GetCount;
    property Empleados[Index: Integer]: TEmpleado read GetEmpleado;
    property EmpleadoPorNombre[Nombre: string]: TEmpleado read GetEmpleadoPorNombre;

    // Métodos CRUD básicos
    procedure AgregarEmpleado(Nombre: string; TarifaHora: Double = 0);
    procedure EliminarEmpleado(Nombre: string);
    procedure ActualizarTarifa(Nombre: string; NuevaTarifa: Double);
    procedure ActivarEmpleado(Nombre: string; Activo: Boolean = True);

    // Búsquedas
    function ExisteEmpleado(Nombre: string): Boolean;
    function ObtenerTarifaEmpleado(Nombre: string): Double;
    function ObtenerListaNombres: TStringList;
    function ObtenerEmpleadosActivos: TStringList;

    // Persistencia
    procedure CargarDesdeArchivo(RutaArchivo: string = '');
    procedure GuardarEnArchivo(RutaArchivo: string = '');
    procedure LimpiarLista;
  end;

// Función de conveniencia para crear gestor global
function ObtenerGestorEmpleados: TGestorEmpleados;

implementation

uses
  System.IOUtils;

var
  GestorGlobal: TGestorEmpleados = nil;

{ TEmpleado }

constructor TEmpleado.Create(ANombre: string; ATarifaHora: Double);
begin
  FNombre := Trim(ANombre);
  FTarifaHora := ATarifaHora;
  FActivo := True;
  FFechaCreacion := Now;
end;

function TEmpleado.ToString: string;
begin
  Result := FNombre + ' (€' + FormatFloat('0.00', FTarifaHora) + '/hora)';
  if not FActivo then
    Result := Result + ' [INACTIVO]';
end;

function TEmpleado.EsValido: Boolean;
begin
  Result := (Trim(FNombre) <> '') and (FTarifaHora >= 0);
end;

{ TGestorEmpleados }

constructor TGestorEmpleados.Create;
begin
  FEmpleados := TObjectList<TEmpleado>.Create(True); // True = posee los objetos
  FArchivoEmpleados := 'empleados.dat';
end;

destructor TGestorEmpleados.Destroy;
begin
  FEmpleados.Free;
  inherited;
end;

function TGestorEmpleados.GetCount: Integer;
begin
  Result := FEmpleados.Count;
end;

function TGestorEmpleados.GetEmpleado(Index: Integer): TEmpleado;
begin
  if (Index >= 0) and (Index < FEmpleados.Count) then
    Result := FEmpleados[Index]
  else
    Result := nil;
end;

function TGestorEmpleados.GetEmpleadoPorNombre(Nombre: string): TEmpleado;
var
  I: Integer;
  NombreBuscado: string;
begin
  Result := nil;
  NombreBuscado := UpperCase(Trim(Nombre));

  for I := 0 to FEmpleados.Count - 1 do
  begin
    if UpperCase(FEmpleados[I].Nombre) = NombreBuscado then
    begin
      Result := FEmpleados[I];
      Break;
    end;
  end;
end;

procedure TGestorEmpleados.AgregarEmpleado(Nombre: string; TarifaHora: Double);
var
  NuevoEmpleado: TEmpleado;
begin
  if Trim(Nombre) = '' then
    raise Exception.Create('El nombre del empleado no puede estar vacío');

  if ExisteEmpleado(Nombre) then
    raise Exception.Create('El empleado "' + Nombre + '" ya existe');

  if TarifaHora < 0 then
    TarifaHora := 0;

  NuevoEmpleado := TEmpleado.Create(Nombre, TarifaHora);
  FEmpleados.Add(NuevoEmpleado);
end;

procedure TGestorEmpleados.EliminarEmpleado(Nombre: string);
var
  Empleado: TEmpleado;
begin
  Empleado := EmpleadoPorNombre[Nombre];
  if Empleado <> nil then
    FEmpleados.Remove(Empleado);
end;

procedure TGestorEmpleados.ActualizarTarifa(Nombre: string; NuevaTarifa: Double);
var
  Empleado: TEmpleado;
begin
  Empleado := EmpleadoPorNombre[Nombre];
  if Empleado <> nil then
    Empleado.TarifaHora := NuevaTarifa;
end;

procedure TGestorEmpleados.ActivarEmpleado(Nombre: string; Activo: Boolean);
var
  Empleado: TEmpleado;
begin
  Empleado := EmpleadoPorNombre[Nombre];
  if Empleado <> nil then
    Empleado.Activo := Activo;
end;

function TGestorEmpleados.ExisteEmpleado(Nombre: string): Boolean;
begin
  Result := EmpleadoPorNombre[Nombre] <> nil;
end;

function TGestorEmpleados.ObtenerTarifaEmpleado(Nombre: string): Double;
var
  Empleado: TEmpleado;
begin
  Empleado := EmpleadoPorNombre[Nombre];
  if Empleado <> nil then
    Result := Empleado.TarifaHora
  else
    Result := 0;
end;

function TGestorEmpleados.ObtenerListaNombres: TStringList;
var
  I: Integer;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;

  for I := 0 to FEmpleados.Count - 1 do
    Result.Add(FEmpleados[I].Nombre);
end;

function TGestorEmpleados.ObtenerEmpleadosActivos: TStringList;
var
  I: Integer;
begin
  Result := TStringList.Create;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;

  for I := 0 to FEmpleados.Count - 1 do
    if FEmpleados[I].Activo then
      Result.Add(FEmpleados[I].Nombre);
end;

procedure TGestorEmpleados.CargarDesdeArchivo(RutaArchivo: string);
var
  Archivo: TStringList;
  I: Integer;
  Linea, Nombre: string;
  Tarifa: Double;
begin
  if RutaArchivo = '' then
    RutaArchivo := FArchivoEmpleados;

  if not FileExists(RutaArchivo) then
    Exit;

  Archivo := TStringList.Create;
  try
    Archivo.LoadFromFile(RutaArchivo);
    LimpiarLista;

    for I := 0 to Archivo.Count - 1 do
    begin
      Linea := Trim(Archivo[I]);
      if (Linea <> '') and (Pos('=', Linea) > 0) then
      begin
        Nombre := Trim(Copy(Linea, 1, Pos('=', Linea) - 1));
        Tarifa := StrToFloatDef(Copy(Linea, Pos('=', Linea) + 1, Length(Linea)), 0);

        try
          AgregarEmpleado(Nombre, Tarifa);
        except
          // Ignorar errores al cargar
        end;
      end;
    end;
  finally
    Archivo.Free;
  end;
end;

procedure TGestorEmpleados.GuardarEnArchivo(RutaArchivo: string);
var
  Archivo: TStringList;
  I: Integer;
begin
  if RutaArchivo = '' then
    RutaArchivo := FArchivoEmpleados;

  Archivo := TStringList.Create;
  try
    for I := 0 to FEmpleados.Count - 1 do
    begin
      if FEmpleados[I].Activo then // Solo guardar activos
        Archivo.Add(FEmpleados[I].Nombre + '=' +
                   FormatFloat('0.00', FEmpleados[I].TarifaHora));
    end;

    Archivo.SaveToFile(RutaArchivo);
  finally
    Archivo.Free;
  end;
end;

procedure TGestorEmpleados.LimpiarLista;
begin
  FEmpleados.Clear;
end;

{ Función global }

function ObtenerGestorEmpleados: TGestorEmpleados;
begin
  if GestorGlobal = nil then
  begin
    GestorGlobal := TGestorEmpleados.Create;
    GestorGlobal.CargarDesdeArchivo;
  end;

  Result := GestorGlobal;
end;

initialization
  // Inicialización vacía por ahora

finalization
  if GestorGlobal <> nil then
  begin
    GestorGlobal.GuardarEnArchivo;
    GestorGlobal.Free;
  end;

end.
