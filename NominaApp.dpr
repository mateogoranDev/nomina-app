program NominaApp;

uses
  Vcl.Forms,
  uPrincipal in 'uPrincipal.pas' {FormPrincipal},
  uReportes in 'uReportes.pas',
  uCalculos in 'uCalculos.pas',
  uEmpleados in 'uEmpleados.pas',
  uConfig in 'uConfig.pas',
  frmHistorico in 'frmHistorico.pas' {FormHistorico};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormPrincipal, FormPrincipal);
  Application.Run;
end.