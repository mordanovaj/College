unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Menus, ExtCtrls,
  Buttons, Grids, Unit2;

type
  TGameRecord = record
    FilmName: string[100];
    Date: TDate;
    Part: Integer;
    IsFree: Boolean;
  end;

  { TFmain }

  TFmain = class(TForm)
    MenuAdd: TMenuItem;
    MenuEdit: TMenuItem;
    MenuDel: TMenuItem;
    SaveFile: TMenuItem;
    OpenFile: TMenuItem;
    Panel1: TPanel;
    bfile: TSpeedButton;
    bZap: TSpeedButton;
    MenuFile: TPopupMenu;
    MenuZap: TPopupMenu;
    SG: TStringGrid;
    procedure bfileClick(Sender: TObject);
    procedure bZapClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure LoadFile(const FileName: string);
    procedure Save(const FileName: string);
    procedure UpdateGrid;
    procedure OpenFileClick(Sender: TObject);
    procedure SaveFileClick(Sender: TObject);
    procedure MenuAddClick(Sender: TObject);
    procedure MenuEditClick(Sender: TObject);
    procedure MenuDelClick(Sender: TObject);
  private
    { private declarations }
    CurrentFileName: string; // Добавлено отсутствующее поле
    FilmRecords: array of TGameRecord; // Добавлено отсутствующее поле
  public
    { public declarations }
  end;

var
  Fmain: TFmain;

implementation

{$R *.lfm}

{ TFmain }

procedure TFmain.LoadFile(const FileName: string);
var
  F: file of TGameRecord;
  Rec: TGameRecord;
begin
  if not FileExists(FileName) then
  begin
    ShowMessage('Файл не найден!');
    Exit;
  end;

  AssignFile(F, FileName);
  try
    Reset(F);
    SetLength(FilmRecords, 0);

    while not Eof(F) do
    begin
      Read(F, Rec);
      SetLength(FilmRecords, Length(FilmRecords) + 1);
      FilmRecords[High(FilmRecords)] := Rec;
    end;

    CurrentFileName := FileName;
    UpdateGrid;
  finally
    CloseFile(F);
  end;
end;

procedure TFmain.Save(const FileName: string);
var
  F: file of TGameRecord;
  i: Integer;
begin
  AssignFile(F, FileName);
  try
    Rewrite(F);
    for i := 0 to High(FilmRecords) do
      Write(F, FilmRecords[i]);
    ShowMessage('Файл сохранён!');
  finally
    CloseFile(F);
  end;
end;

procedure TFmain.UpdateGrid;
var
  i: Integer;
begin
  SG.RowCount := 1;

  SG.Cells[0, 0] := 'Название фильма';
  SG.Cells[1, 0] := 'Дата выхода';
  SG.Cells[2, 0] := 'Количество частей';
  SG.Cells[3, 0] := 'Бесплатная?';

  for i := 0 to High(FilmRecords) do
  begin
    SG.RowCount := SG.RowCount + 1;
    SG.Cells[0, i+1] := FilmRecords[i].FilmName;
    SG.Cells[1, i+1] := DateToStr(FilmRecords[i].Date);
    SG.Cells[2, i+1] := IntToStr(FilmRecords[i].Part);
    SG.Cells[3, i+1] := BoolToStr(FilmRecords[i].IsFree, 'Да', 'Нет');
  end;
end;
procedure TFmain.OpenFileClick(Sender: TObject);
var
  OpenDialog: TOpenDialog;
begin
  OpenDialog := TOpenDialog.Create(nil);
  try
    OpenDialog.Filter := 'Film files (*.dat)|*.dat';
    if OpenDialog.Execute then
      LoadFile(OpenDialog.FileName);
  finally
    OpenDialog.Free;
  end;
end;

procedure TFmain.SaveFileClick(Sender: TObject);
var
  SaveDialog: TSaveDialog;
begin
  if CurrentFileName = '' then
    begin
      SaveDialog := TSaveDialog.Create(nil);
      try
        SaveDialog.Filter := 'Film files (*.dat)|*.dat';
        SaveDialog.DefaultExt := 'dat';
        SaveDialog.Title := 'Сохранить файл';

        if SaveDialog.Execute then
          CurrentFileName := SaveDialog.FileName
        else
          Exit;
      finally
        SaveDialog.Free;
      end;
    end;
    Save(CurrentFileName);
  end;

procedure TFmain.MenuAddClick(Sender: TObject);
begin
  FEdit.EName.Text := '';
  FEdit.Date.Date := Now();
  FEdit.Col.Value := 1;
  FEdit.Money.Checked := False;

  if FEdit.ShowModal = mrOk then
  begin
    SetLength(FilmRecords, Length(FilmRecords) + 1);
    FilmRecords[High(FilmRecords)].FilmName := FEdit.EName.Text;
    FilmRecords[High(FilmRecords)].Date := FEdit.Date.Date;
    FilmRecords[High(FilmRecords)].Part := FEdit.Col.Value;
    FilmRecords[High(FilmRecords)].IsFree := FEdit.Money.Checked;
    UpdateGrid;
end;
end;

procedure TFmain.MenuEditClick(Sender: TObject);
begin
  if (SG.Row < 1) or (Length(FilmRecords) = 0) then Exit;
  FEdit.EName.Text := FilmRecords[SG.Row-1].FilmName;
  FEdit.Date.Date := FilmRecords[SG.Row-1].Date;
  FEdit.Col.Value := FilmRecords[SG.Row-1].Part;
  FEdit.Money.Checked := FilmRecords[SG.Row-1].IsFree;

  if FEdit.ShowModal = mrOk then
  begin
    FilmRecords[SG.Row-1].FilmName := FEdit.EName.Text;
    FilmRecords[SG.Row-1].Date := FEdit.Date.Date;
    FilmRecords[SG.Row-1].Part := FEdit.Col.Value;
    FilmRecords[SG.Row-1].IsFree := FEdit.Money.Checked;
    UpdateGrid;
  end;
end;

procedure TFmain.MenuDelClick(Sender: TObject);
var
i: Integer;
begin
  if (SG.Row < 1) or (Length(FilmRecords) = 0) then Exit;
  begin
    for i := SG.Row-1 to High(FilmRecords)-1 do
      FilmRecords[i] := FilmRecords[i+1];
    SetLength(FilmRecords, Length(FilmRecords)-1);

    UpdateGrid;
  end;
end;

procedure TFmain.bfileClick(Sender: TObject);
var
  P: TPoint;
begin
  P := bfile.ClientToScreen(Point(0, bfile.Height));
  MenuFile.Popup(P.X, P.Y);
end;

procedure TFmain.bZapClick(Sender: TObject);
var
  P: TPoint;
begin
  P := bZap.ClientToScreen(Point(0, bZap.Height));
  MenuZap.Popup(P.X, P.Y);
end;

procedure TFmain.FormCreate(Sender: TObject);
begin

end;

end.
