unit uCalculos;

interface

uses
  System.SysUtils, System.Math;

type
  // Estructura para datos de nómina
  TDatosNomina = record
    Empleado: string;
    Mes: string;
    Anio: string;
    TarifaHora: Double;
    HorasExtra: Double;
    Comisiones: Double;
    Gratificacion: Double;
    Locomocion: Double;
    Otros: Double;
    Deudas: Double;

    procedure Inicializar;
    function ValidarDatos: Boolean;
    function ToString: string;
  end;

  // Resultado de cálculo
  TResultadoCalculo = record
    TotalHorasExtra: Double;
    TotalConceptos: Double;
    TotalDeducciones: Double;
    TotalNeto: Double;
    EsValido: Boolean;
    MensajeError: string;

    function ToString: string;
    function ToStringDetallado: string;
  end;

  // Calculadora principal
  TCalculadoraNomina = class
  private
    class function CalcularHorasExtra(TarifaHora, HorasExtra: Double): Double;
    class function CalcularTotalConceptos(Comisiones, Gratificacion,
      Locomocion, Otros: Double): Double;
  public
    class function CalcularNomina(Datos: TDatosNomina): TResultadoCalculo;
    class function ValidarNumero(Texto: string; out Valor: Double): Boolean;
    class function FormatearMoneda(Valor: Double): string;
    class function FormatearNumero(Valor: Double; Decimales: Integer = 2): string;
  end;

  // Validador de entradas
  TValidador = class
  public
    class function EsNumeroValido(Texto: string): Boolean;
    class function EsTextoValido(Texto: string; LongitudMinima: Integer = 1): Boolean;
    class function EsTarifaValida(Tarifa: Double): Boolean;
    class function EsCantidadHorasValida(Horas: Double): Boolean;
    class function EsMontoValido(Monto: Double; PermitirNegativo: Boolean = False): Boolean;
  end;

implementation

{ TDatosNomina }

procedure TDatosNomina.Inicializar;
begin
  Empleado := '';
  Mes := '';
  Anio := '';
  TarifaHora := 0;
  HorasExtra := 0;
  Comisiones := 0;
  Gratificacion := 0;
  Locomocion := 0;
  Otros := 0;
  Deudas := 0;
end;

function TDatosNomina.ValidarDatos: Boolean;
begin
  Result := (Trim(Empleado) <> '') and
            (Trim(Mes) <> '') and
            (Trim(Anio) <> '') and
            (TarifaHora >= 0) and
            (HorasExtra >= 0) and
            (Comisiones >= 0) and
            (Gratificacion >= 0) and
            (Locomocion >= 0) and
            (Otros >= 0) and
            (Deudas >= 0);
end;

function TDatosNomina.ToString: string;
begin
  Result :=
    'Empleado: ' + Empleado + ' | ' +
    'Período: ' + Mes + ' ' + Anio + ' | ' +
    'Tarifa: €' + FormatFloat('0.00', TarifaHora) + '/h';
end;

{ TResultadoCalculo }

function TResultadoCalculo.ToString: string;
begin
  Result := 'Total Neto: €' + FormatFloat('#,##0.00', TotalNeto);
end;

function TResultadoCalculo.ToStringDetallado: string;
begin
  Result :=
    'DESGLOSE DEL CÁLCULO:' + #13#10 +
    '=====================' + #13#10 +
    'Pago Horas Extra: €' + FormatFloat('#,##0.00', TotalHorasExtra) + #13#10 +
    'Total Conceptos: €' + FormatFloat('#,##0.00', TotalConceptos) + #13#10 +
    'Total Deducciones: €' + FormatFloat('#,##0.00', TotalDeducciones) + #13#10 +
    '---------------------' + #13#10 +
    'TOTAL NETO: €' + FormatFloat('#,##0.00', TotalNeto);
end;

{ TCalculadoraNomina }

class function TCalculadoraNomina.CalcularHorasExtra(TarifaHora, HorasExtra: Double): Double;
begin
  // Cálculo simple: tarifa por hora * horas extra
  Result := TarifaHora * HorasExtra;
end;

class function TCalculadoraNomina.CalcularTotalConceptos(Comisiones, Gratificacion,
  Locomocion, Otros: Double): Double;
begin
  Result := Comisiones + Gratificacion + Locomocion + Otros;
end;

class function TCalculadoraNomina.CalcularNomina(Datos: TDatosNomina): TResultadoCalculo;
begin
  // Inicializar resultado
  Result.EsValido := False;
  Result.MensajeError := '';

  // Validar datos básicos
  if not Datos.ValidarDatos then
  begin
    Result.MensajeError := 'Datos de nómina inválidos';
    Exit;
  end;

  if Datos.TarifaHora <= 0 then
  begin
    Result.MensajeError := 'La tarifa por hora debe ser mayor a 0';
    Exit;
  end;

  try
    // Calcular componentes
    Result.TotalHorasExtra := CalcularHorasExtra(Datos.TarifaHora, Datos.HorasExtra);
    Result.TotalConceptos := CalcularTotalConceptos(
      Datos.Comisiones,
      Datos.Gratificacion,
      Datos.Locomocion,
      Datos.Otros
    );
    Result.TotalDeducciones := Datos.Deudas;

    // Calcular total neto
    Result.TotalNeto := Result.TotalHorasExtra +
                       Result.TotalConceptos -
                       Result.TotalDeducciones;

    // Validar que no sea negativo (a menos que haya deudas mayores)
    if Result.TotalNeto < 0 then
    begin
      Result.MensajeError := 'El total neto no puede ser negativo';
      Result.EsValido := False;
    end
    else
    begin
      Result.EsValido := True;
    end;

  except
    on E: Exception do
    begin
      Result.MensajeError := 'Error en cálculo: ' + E.Message;
      Result.EsValido := False;
    end;
  end;
end;

class function TCalculadoraNomina.ValidarNumero(Texto: string; out Valor: Double): Boolean;
begin
  Result := TryStrToFloat(Texto, Valor);
  if Result then
    Valor := RoundTo(Valor, -2); // Redondear a 2 decimales
end;

class function TCalculadoraNomina.FormatearMoneda(Valor: Double): string;
begin
  Result := '€' + FormatFloat('#,##0.00', Valor);
end;

class function TCalculadoraNomina.FormatearNumero(Valor: Double; Decimales: Integer = 2): string;
begin
  Result := FormatFloat('0.' + StringOfChar('0', Decimales), Valor);
end;

{ TValidador }

class function TValidador.EsNumeroValido(Texto: string): Boolean;
var
  Valor: Double;
begin
  Result := TryStrToFloat(Texto, Valor) and (Valor >= 0);
end;

class function TValidador.EsTextoValido(Texto: string; LongitudMinima: Integer = 1): Boolean;
begin
  Result := Length(Trim(Texto)) >= LongitudMinima;
end;

class function TValidador.EsTarifaValida(Tarifa: Double): Boolean;
begin
  Result := (Tarifa >= 7.25) and (Tarifa <= 500); // Rango razonable
end;

class function TValidador.EsCantidadHorasValida(Horas: Double): Boolean;
begin
  Result := (Horas >= 0) and (Horas <= 300); // Máximo 300 horas/mes
end;

class function TValidador.EsMontoValido(Monto: Double; PermitirNegativo: Boolean = False): Boolean;
begin
  if PermitirNegativo then
    Result := (Monto >= -1000000) and (Monto <= 1000000) // Rango amplio
  else
    Result := (Monto >= 0) and (Monto <= 1000000);
end;

end.
