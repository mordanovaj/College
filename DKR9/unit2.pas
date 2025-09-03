unit Unit2;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, EditBtn,
  Spin, Buttons;

type
   TGameRecord = record
    GameName: string[100];
    ReleaseDate: TDate;
    PartsCount: Integer;
    IsFree: Boolean;
  end;

  { TFEdit }

  TFEdit = class(TForm)
    bCancel: TBitBtn;
    bSave: TBitBtn;
    Money: TCheckBox;
    Date: TDateEdit;
    EName: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Col: TSpinEdit;
    procedure FormShow(Sender: TObject);

  private

  public

  end;

var
  FEdit: TFEdit;

implementation

{$R *.lfm}

{ TFEdit }

procedure TFEdit.FormShow(Sender: TObject);
begin
  EName.SetFocus;
end;

end.

