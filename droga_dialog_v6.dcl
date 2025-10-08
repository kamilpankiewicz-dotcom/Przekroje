// Plik DCL dla aplikacji PrzekrojDrogi_v6.1

przekroj_drogi_dialog : dialog {
  label = "Generator Przekroju Drogi v6.1";
  
  : row {
    : boxed_column {
      label = "Parametry jezdni i pobocza";
      : edit_box { key = "szer_pol_jezdni"; label = "Szerokosc polowki jezdni [m]:"; width = 12; }
      : edit_box { key = "spadek_jezdni"; label = "Spadek jezdni [%]:"; width = 12; }
      : edit_box { key = "szer_pobocza"; label = "Szerokosc pobocza [m]:"; width = 12; }
      : edit_box { key = "spadek_pobocza"; label = "Spadek pobocza [%]:"; width = 12; }
    }
    : boxed_column {
      label = "Konfiguracja chodnika";
      : radio_column {
        : radio_button { key = "chodnik_brak"; label = "Brak chodnika"; value = "1"; }
        : radio_button { key = "chodnik_prawy"; label = "Chodnik po prawej stronie"; }
        : radio_button { key = "chodnik_lewy"; label = "Chodnik po lewej stronie"; }
        : radio_button { key = "chodnik_oba"; label = "Chodnik po obu stronach"; }
      }
      : edit_box { key = "szer_chodnika"; label = "Szerokosc chodnika [m]:"; width = 12; }
      : edit_box { key = "gr_kostki"; label = "Grubosc kostki [m]:"; width = 12; }
      : edit_box { key = "gr_podsypki_chodnik"; label = "Grubosc podsypki [m]:"; width = 12; }
      : edit_box { key = "wyniesienie_kraw"; label = "Wyniesienie kraweznika [m]:"; width = 12; }
    }
  }

  : boxed_column {
    label = "Warstwy konstrukcyjne jezdni (grubosc 0 = nie rysuj)";
    : row {
      : column { : text { label = "Grubosc [m]"; } : edit_box { key = "gr_w1"; width = 8; } : edit_box { key = "gr_w2"; width = 8; } : edit_box { key = "gr_w3"; width = 8; } : edit_box { key = "gr_w4"; width = 8; } : edit_box { key = "gr_w5"; width = 8; } }
      : column { : text { label = "Opis warstwy w legendzie"; } : edit_box { key = "op_w1"; width = 45; } : edit_box { key = "op_w2"; width = 45; } : edit_box { key = "op_w3"; width = 45; } : edit_box { key = "op_w4"; width = 45; } : edit_box { key = "op_w5"; width = 45; } }
    }
  }
  
  : boxed_row {
    label = "Opcje rysowania i skali";
    : column {
        : toggle { key = "rysuj_os"; label = "Rysuj os"; }
        : toggle { key = "rysuj_wymiary"; label = "Rysuj wymiary i spadki"; }
        : toggle { key = "rysuj_legende"; label = "Rysuj legende"; }
        : toggle { key = "rysuj_etykiety"; label = "Dodaj etykiety (Jezdnia...)"; }
    }
    : column {
        : edit_box { key = "skala_rysunku"; label = "Skala geometrii:"; width = 8; }
        : edit_box { key = "skala_opisu"; label = "Skala opisu (np. 100 dla 1:100):"; width = 8; }
        : toggle { key = "wym_adnotacyjne"; label = "Wymiary adnotacyjne"; }
    }
  }
  ok_cancel;
}