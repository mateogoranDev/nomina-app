unit uReportes;

interface

uses
  System.Classes, System.SysUtils, Vcl.Dialogs, Winapi.Windows, ShellApi;

type
  TReporteNomina = class
  private
    FEmpleado: string;
    FMes: string;
    FAnio: string;
    FTarifaHora: Double;
    FHorasExtra: Double;
    FComisiones: Double;
    FGratificacion: Double;
    FLocomocion: Double;
    FOtros: Double;
    FDeudas: Double;
    FTotal: Double;
    FFecha: TDateTime;
  public
    constructor Create;

    // Propiedades
    property Empleado: string read FEmpleado write FEmpleado;
    property Mes: string read FMes write FMes;
    property Anio: string read FAnio write FAnio;
    property TarifaHora: Double read FTarifaHora write FTarifaHora;
    property HorasExtra: Double read FHorasExtra write FHorasExtra;
    property Comisiones: Double read FComisiones write FComisiones;
    property Gratificacion: Double read FGratificacion write FGratificacion;
    property Locomocion: Double read FLocomocion write FLocomocion;
    property Otros: Double read FOtros write FOtros;
    property Deudas: Double read FDeudas write FDeudas;
    property Total: Double read FTotal write FTotal;
    property Fecha: TDateTime read FFecha write FFecha;

    // Métodos
    function GenerarReporteHTML: string;
    function GenerarReporteTexto: string;
    procedure GuardarComoHTML(RutaArchivo: string);
    procedure GuardarComoTexto(RutaArchivo: string);
    procedure ImprimirReporte;
    procedure AbrirEnNavegador;
  end;

  TGeneradorReportes = class
  public
    class function CrearReporteNomina(
      Empleado, Mes, Anio: string;
      TarifaHora, HorasExtra, Comisiones, Gratificacion,
      Locomocion, Otros, Deudas, Total: Double): TReporteNomina;
  end;

implementation

{ TReporteNomina }

constructor TReporteNomina.Create;
begin
  FFecha := Now;
end;

function TReporteNomina.GenerarReporteHTML: string;
var
  HTML: TStringList;
begin
  HTML := TStringList.Create;
  try
    // Cabecera HTML con estilos optimizados para A4 en B/N
    HTML.Add('<!DOCTYPE html>');
    HTML.Add('<html lang="es">');
    HTML.Add('<head>');
    HTML.Add('    <meta charset="UTF-8">');
    HTML.Add('    <meta name="viewport" content="width=device-width, initial-scale=1.0">');
    HTML.Add('    <title>Comprobante de nómina</title>');
    HTML.Add('    <style>');
    HTML.Add('        /* Estilos para impresión A4 en blanco y negro */');
    HTML.Add('        @page {');
    HTML.Add('            size: A4;');
    HTML.Add('            margin: 1.5cm;');
    HTML.Add('        }');
    HTML.Add('        body {');
    HTML.Add('            font-family: Arial, Helvetica, sans-serif;');
    HTML.Add('            margin: 0;');
    HTML.Add('            padding: 0;');
    HTML.Add('            background: white;');
    HTML.Add('            color: black;');
    HTML.Add('            font-size: 11pt;');
    HTML.Add('            line-height: 1.3;');
    HTML.Add('        }');
    HTML.Add('        .container {');
    HTML.Add('            max-width: 100%;');
    HTML.Add('            margin: 0 auto;');
    HTML.Add('        }');
    HTML.Add('        .header {');
    HTML.Add('            text-align: center;');
    HTML.Add('            border-bottom: 2px solid #000;');
    HTML.Add('            padding-bottom: 10px;');
    HTML.Add('            margin-bottom: 15px;');
    HTML.Add('        }');
    HTML.Add('        .header h1 {');
    HTML.Add('            margin: 0;');
    HTML.Add('            font-size: 18pt;');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            text-transform: uppercase;');
    HTML.Add('        }');
    HTML.Add('        .header .subtitle {');
    HTML.Add('            font-size: 10pt;');
    HTML.Add('            color: #444;');
    HTML.Add('        }');
    HTML.Add('        .info-grid {');
    HTML.Add('            display: grid;');
    HTML.Add('            grid-template-columns: 1fr 1fr;');
    HTML.Add('            gap: 10px;');
    HTML.Add('            margin-bottom: 20px;');
    HTML.Add('            border: 1px solid #ccc;');
    HTML.Add('            padding: 10px;');
    HTML.Add('            background-color: #f9f9f9;');
    HTML.Add('        }');
    HTML.Add('        .info-item {');
    HTML.Add('            padding: 3px 0;');
    HTML.Add('        }');
    HTML.Add('        .info-label {');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            font-size: 10pt;');
    HTML.Add('            color: #000;');
    HTML.Add('        }');
    HTML.Add('        .info-value {');
    HTML.Add('            font-size: 11pt;');
    HTML.Add('        }');
    HTML.Add('        .section-title {');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            font-size: 13pt;');
    HTML.Add('            border-bottom: 1px solid #000;');
    HTML.Add('            padding-bottom: 4px;');
    HTML.Add('            margin: 20px 0 10px 0;');
    HTML.Add('            text-transform: uppercase;');
    HTML.Add('        }');
    HTML.Add('        table {');
    HTML.Add('            width: 100%;');
    HTML.Add('            border-collapse: collapse;');
    HTML.Add('            margin: 10px 0;');
    HTML.Add('            font-size: 10pt;');
    HTML.Add('        }');
    HTML.Add('        th {');
    HTML.Add('            background-color: #333;');
    HTML.Add('            color: white;');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            padding: 8px 5px;');
    HTML.Add('            text-align: left;');
    HTML.Add('            border: 1px solid #000;');
    HTML.Add('        }');
    HTML.Add('        td {');
    HTML.Add('            padding: 6px 5px;');
    HTML.Add('            border: 1px solid #ccc;');
    HTML.Add('        }');
    HTML.Add('        tr:nth-child(even) {');
    HTML.Add('            background-color: #f2f2f2;');
    HTML.Add('        }');
    HTML.Add('        .total-row {');
    HTML.Add('            background-color: #e0e0e0 !important;');
    HTML.Add('            font-weight: bold;');
    HTML.Add('        }');
    HTML.Add('        .total-box {');
    HTML.Add('            background-color: #e0e0e0;');
    HTML.Add('            border: 2px solid #000;');
    HTML.Add('            padding: 12px 15px;');
    HTML.Add('            margin: 20px 0;');
    HTML.Add('            display: flex;');
    HTML.Add('            justify-content: space-between;');
    HTML.Add('            align-items: center;');
    HTML.Add('        }');
    HTML.Add('        .total-label {');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            font-size: 14pt;');
    HTML.Add('            text-transform: uppercase;');
    HTML.Add('        }');
    HTML.Add('        .total-amount {');
    HTML.Add('            font-weight: bold;');
    HTML.Add('            font-size: 18pt;');
    HTML.Add('            color: #000;');
    HTML.Add('        }');
    HTML.Add('        .signatures {');
    HTML.Add('            display: flex;');
    HTML.Add('            justify-content: space-between;');
    HTML.Add('            margin: 30px 0 20px 0;');
    HTML.Add('        }');
    HTML.Add('        .signature-item {');
    HTML.Add('            width: 45%;');
    HTML.Add('            text-align: center;');
    HTML.Add('        }');
    HTML.Add('        .signature-line {');
    HTML.Add('            border-top: 1px solid #000;');
    HTML.Add('            width: 100%;');
    HTML.Add('            padding-top: 8px;');
    HTML.Add('            margin-top: 5px;');
    HTML.Add('            font-size: 10pt;');
    HTML.Add('        }');
    HTML.Add('        .footer {');
    HTML.Add('            margin-top: 30px;');
    HTML.Add('            text-align: center;');
    HTML.Add('            font-size: 8pt;');
    HTML.Add('            color: #444;');
    HTML.Add('            border-top: 1px solid #ccc;');
    HTML.Add('            padding-top: 10px;');
    HTML.Add('        }');
    HTML.Add('        .badge {');
    HTML.Add('            background-color: #666;');
    HTML.Add('            color: white;');
    HTML.Add('            padding: 2px 6px;');
    HTML.Add('            border-radius: 3px;');
    HTML.Add('            font-size: 9pt;');
    HTML.Add('        }');
    HTML.Add('        /* Asegurar que todo sea en blanco y negro para impresión */');
    HTML.Add('        @media print {');
    HTML.Add('            body {');
    HTML.Add('                color: black;');
    HTML.Add('            }');
    HTML.Add('            th {');
    HTML.Add('                background-color: black !important;');
    HTML.Add('                color: white !important;');
    HTML.Add('            }');
    HTML.Add('            .total-box {');
    HTML.Add('                background-color: #ccc !important;');
    HTML.Add('                border: 2px solid black !important;');
    HTML.Add('            }');
    HTML.Add('        }');
    HTML.Add('    </style>');
    HTML.Add('</head>');
    HTML.Add('<body>');

    // Contenido principal
    HTML.Add('    <div class="container">');
    HTML.Add('        <div class="header">');
    HTML.Add('            <h1>COMPROBANTE DE NÓMINA</h1>');
    HTML.Add('            <div class="subtitle">Sistema de Gestión de Nóminas</div>');
    HTML.Add('        </div>');

    // Información general en grid
    HTML.Add('        <div class="info-grid">');
    HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">Fecha de emisión:</span>');
    HTML.Add('                <span class="info-value">' + FormatDateTime('dd/mm/yyyy', FFecha) + '</span>');
    HTML.Add('            </div>');
    HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">Hora:</span>');
    HTML.Add('                <span class="info-value">' + FormatDateTime('hh:nn', FFecha) + '</span>');
    HTML.Add('            </div>');
    HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">Período:</span>');
    HTML.Add('                <span class="info-value">' + FMes + ' ' + FAnio + '</span>');
    HTML.Add('            </div>');
    HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">Empleado:</span>');
    HTML.Add('                <span class="info-value"><strong>' + FEmpleado + '</strong></span>');
    HTML.Add('            </div>');
   {{ HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">N° de referencia:</span>');
    HTML.Add('              <span class="info-value">NOM-' + FormatDateTime('yymmddhhnn', FFecha) + '</span>');
    HTML.Add('            </div>');  }
    HTML.Add('            <div class="info-item">');
    HTML.Add('                <span class="info-label">Tarifa por hora:</span>');
    HTML.Add('                <span class="info-value">€' + FormatFloat('0.00', FTarifaHora) + '</span>');
    HTML.Add('            </div>');
    HTML.Add('        </div>');

    // Detalle de cálculo
    HTML.Add('        <div class="section-title">DETALLE DEL CÁLCULO</div>');
    HTML.Add('        <table>');
    HTML.Add('            <thead>');
    HTML.Add('                <tr>');
    HTML.Add('                    <th>Concepto</th>');
    HTML.Add('                    <th>Detalle</th>');
    HTML.Add('                    <th>Monto (€)</th>');
    HTML.Add('                </tr>');
    HTML.Add('            </thead>');
    HTML.Add('            <tbody>');

    // Pago por horas extra
    HTML.Add('                <tr>');
    HTML.Add('                    <td>Pago horas extra</td>');
    HTML.Add('                    <td>' + FormatFloat('0.00', FTarifaHora) + ' €/hora × ' +
            FormatFloat('0', FHorasExtra) + ' horas</td>');
    HTML.Add('                    <td style="text-align: right;">' + FormatFloat('#,##0.00', FTarifaHora * FHorasExtra) + '</td>');
    HTML.Add('                </tr>');

    // Otros conceptos
    if FComisiones > 0 then
    begin
      HTML.Add('                <tr>');
      HTML.Add('                    <td>Comisiones</td>');
      HTML.Add('                    <td>Por ventas / logros</td>');
      HTML.Add('                    <td style="text-align: right;">' + FormatFloat('#,##0.00', FComisiones) + '</td>');
      HTML.Add('                </tr>');
    end;

    if FGratificacion > 0 then
    begin
      HTML.Add('                <tr>');
      HTML.Add('                    <td>Gratificación</td>');
      HTML.Add('                    <td>Bonus especial</td>');
      HTML.Add('                    <td style="text-align: right;">' + FormatFloat('#,##0.00', FGratificacion) + '</td>');
      HTML.Add('                </tr>');
    end;

    if FLocomocion > 0 then
    begin
      HTML.Add('                <tr>');
      HTML.Add('                    <td>Locomoción</td>');
      HTML.Add('                    <td>Transporte</td>');
      HTML.Add('                    <td style="text-align: right;">' + FormatFloat('#,##0.00', FLocomocion) + '</td>');
      HTML.Add('                </tr>');
    end;

    if FOtros > 0 then
    begin
      HTML.Add('                <tr>');
      HTML.Add('                    <td>Otros conceptos</td>');
      HTML.Add('                    <td>Varios</td>');
      HTML.Add('                    <td style="text-align: right;">' + FormatFloat('#,##0.00', FOtros) + '</td>');
      HTML.Add('                </tr>');
    end;

    if FDeudas > 0 then
    begin
      HTML.Add('                <tr>');
      HTML.Add('                    <td>Deducciones / deudas</td>');
      HTML.Add('                    <td>A descontar</td>');
      HTML.Add('                    <td style="text-align: right;">(' + FormatFloat('#,##0.00', FDeudas) + ')</td>');
      HTML.Add('                </tr>');
    end;

    // Fila de total en la tabla (opcional, para más detalle)
    HTML.Add('                <tr class="total-row">');
    HTML.Add('                    <td colspan="2" style="text-align: right;"><strong>TOTAL A PAGAR</strong></td>');
    HTML.Add('                    <td style="text-align: right;"><strong>' + FormatFloat('#,##0.00', FTotal) + '</strong></td>');
    HTML.Add('                </tr>');

    HTML.Add('            </tbody>');
    HTML.Add('        </table>');

    // Resumen total destacado
    HTML.Add('        <div class="total-box">');
    HTML.Add('            <span class="total-label">TOTAL NETO:</span>');
    HTML.Add('            <span class="total-amount">€ ' + FormatFloat('#,##0.00', FTotal) + '</span>');
    HTML.Add('        </div>');

    // Firmas
    HTML.Add('        <div class="signatures">');
    HTML.Add('            <div class="signature-item">');
    HTML.Add('                <div>Firma del empleado</div>');
    HTML.Add('                <div class="signature-line">' + FEmpleado + '</div>');
    HTML.Add('            </div>');
    HTML.Add('            <div class="signature-item">');
    HTML.Add('                <div>Firma del responsable</div>');
    HTML.Add('                <div class="signature-line">______________________</div>');
    HTML.Add('            </div>');
    HTML.Add('        </div>');

    // Pie de página
    HTML.Add('        <div class="footer">');
    HTML.Add('            <p>Documento válido como comprobante de pago | Generado: ' +
            FormatDateTime('dd/mm/yyyy hh:nn', FFecha) + '</p>');
    HTML.Add('            <p>Sistema de Gestión de Nóminas - Conserve este documento para sus registros</p>');
    HTML.Add('        </div>');

    HTML.Add('    </div>');
    HTML.Add('</body>');
    HTML.Add('</html>');

    Result := HTML.Text;
  finally
    HTML.Free;
  end;
end;

function TReporteNomina.GenerarReporteTexto: string;
begin
  Result :=
    '==========================================' + #13#10 +
    '           COMPROBANTE DE NÓMINA          ' + #13#10 +
    '==========================================' + #13#10 +
    'Fecha: ' + FormatDateTime('dd/mm/yyyy hh:nn', FFecha) + #13#10 +
    'Empleado: ' + FEmpleado + #13#10 +
    'Período: ' + FMes + ' ' + FAnio + #13#10 +
    '------------------------------------------' + #13#10 +
    'Detalle:' + #13#10 +
    '  Tarifa por hora: €' + FormatFloat('0.00', FTarifaHora) + #13#10 +
    '  Horas extra: ' + FormatFloat('0', FHorasExtra) + ' horas' + #13#10 +
    '  Total horas extra: €' + FormatFloat('#,##0.00', FTarifaHora * FHorasExtra) + #13#10 +
    '  Comisiones: €' + FormatFloat('#,##0.00', FComisiones) + #13#10 +
    '  Gratificación: €' + FormatFloat('#,##0.00', FGratificacion) + #13#10 +
    '  Locomoción: €' + FormatFloat('#,##0.00', FLocomocion) + #13#10 +
    '  Otros: €' + FormatFloat('#,##0.00', FOtros) + #13#10 +
    '  Deudas: €' + FormatFloat('#,##0.00', FDeudas) + #13#10 +
    '------------------------------------------' + #13#10 +
    'TOTAL A PAGAR: €' + FormatFloat('#,##0.00', FTotal) + #13#10 +
    '==========================================';
end;

procedure TReporteNomina.GuardarComoHTML(RutaArchivo: string);
var
  HTML: TStringList;
begin
  HTML := TStringList.Create;
  try
    HTML.Text := GenerarReporteHTML;
    HTML.SaveToFile(RutaArchivo, TEncoding.UTF8);
  finally
    HTML.Free;
  end;
end;

procedure TReporteNomina.GuardarComoTexto(RutaArchivo: string);
var
  Texto: TStringList;
begin
  Texto := TStringList.Create;
  try
    Texto.Text := GenerarReporteTexto;
    Texto.SaveToFile(RutaArchivo);
  finally
    Texto.Free;
  end;
end;

procedure TReporteNomina.ImprimirReporte;
var
  HTMLFile, TempFile: string;
begin
  // Crear archivo HTML temporal
  TempFile := GetEnvironmentVariable('TEMP') + '\nomina_' +
             FormatDateTime('yyyymmdd_hhnnss', Now) + '.html';

  GuardarComoHTML(TempFile);

  // Abrir en navegador para imprimir
  ShellExecute(0, 'open', PChar(TempFile), nil, nil, SW_SHOWNORMAL);

  ShowMessage('Reporte generado.' + #13#10 +
              'Para imprimir: presione Ctrl+P en el navegador');
end;

procedure TReporteNomina.AbrirEnNavegador;
var
  HTMLFile: string;
begin
  HTMLFile := ExtractFilePath(ParamStr(0)) + 'reporte_nomina_' +
             FormatDateTime('yyyymmdd_hhnnss', Now) + '.html';

  GuardarComoHTML(HTMLFile);
  ShellExecute(0, 'open', PChar(HTMLFile), nil, nil, SW_SHOWNORMAL);
end;

{ TGeneradorReportes }

class function TGeneradorReportes.CrearReporteNomina(
  Empleado, Mes, Anio: string;
  TarifaHora, HorasExtra, Comisiones, Gratificacion,
  Locomocion, Otros, Deudas, Total: Double): TReporteNomina;
begin
  Result := TReporteNomina.Create;

  Result.Empleado := Empleado;
  Result.Mes := Mes;
  Result.Anio := Anio;
  Result.TarifaHora := TarifaHora;
  Result.HorasExtra := HorasExtra;
  Result.Comisiones := Comisiones;
  Result.Gratificacion := Gratificacion;
  Result.Locomocion := Locomocion;
  Result.Otros := Otros;
  Result.Deudas := Deudas;
  Result.Total := Total;
  Result.Fecha := Now;
end;

end.
