// przekroj_drogowy_v50.dcl
// Dialog do wprowadzania parametrów przekroju drogowego - wersja 5.0

przekroj_dialog : dialog {
    label = "Przekrój konstrukcyjny drogi v5.0";
    
    : row {
        : column {
            : boxed_column {
                label = "Informacje ogólne";
                
                : row {
                    : text { label = "Tytuł przekroju:"; width = 22; }
                    : edit_box { key = "tytul_przekroju"; width = 30; }
                }
                
                : row {
                    : text { label = "Opis skali:"; width = 22; }
                    : edit_box { key = "skala_opis"; width = 30; }
                }
                
                // NOWE - typ przekroju i parametry łuku
                : row {
                    : text { label = "Typ przekroju:"; width = 22; }
                    : popup_list { 
                        key = "typ_przekroju"; 
                        width = 30;
                        list = "Prosty\nNa łuku poziomym";
                    }
                }
                
                : row {
                    : text { label = "Promień łuku [m]:"; width = 22; }
                    : edit_box { key = "promien_luku"; width = 10; }
                    : text { label = "Prędkość [km/h]:"; }
                    : edit_box { key = "predkosc_proj"; width = 8; }
                }
            }
            
            : boxed_column {
                label = "Geometria drogi";
                
                : row {
                    : text { label = "Szerokoœæ jezdni [m]:"; width = 22; }
                    : edit_box { key = "szer_jezdni"; width = 8; }
                }
                
                : row {
                    : text { label = "Szer. pobocza L [m]:"; width = 22; }
                    : edit_box { key = "szer_pobocza_l"; width = 8; }
                }
                
                : row {
                    : text { label = "Szer. pobocza P [m]:"; width = 22; }
                    : edit_box { key = "szer_pobocza_p"; width = 8; }
                }
                
                : row {
                    : text { label = "Nachylenie jezdni [%]:"; width = 22; }
                    : edit_box { key = "nachylenie_jezdni"; width = 8; }
                }
                
                : row {
                    : text { label = "Nachylenie pobocza [%]:"; width = 22; }
                    : edit_box { key = "nachylenie_pobocza"; width = 8; }
                }
            }
            
            : boxed_column {
                label = "Odwodnienie - rów trapezowy (0 = brak)";
                
                : row {
                    : text { label = "G³êb. rowu L [m]:"; width = 22; }
                    : edit_box { key = "glebokosc_rowu_l"; width = 8; }
                }
                
                : row {
                    : text { label = "Szer. dna rowu L [m]:"; width = 22; }
                    : edit_box { key = "szer_dna_rowu_l"; width = 8; }
                }
                
                : row {
                    : text { label = "G³êb. rowu P [m]:"; width = 22; }
                    : edit_box { key = "glebokosc_rowu_p"; width = 8; }
                }
                
                : row {
                    : text { label = "Szer. dna rowu P [m]:"; width = 22; }
                    : edit_box { key = "szer_dna_rowu_p"; width = 8; }
                }
                
                : row {
                    : text { label = "Nachylenie skarpy [1:x]:"; width = 22; }
                    : edit_box { key = "nachylenie_skarpy"; width = 8; }
                }
            }
            
            : boxed_column {
                label = "Chodniki i krawê¿niki (0 = brak)";
                
                : row {
                    : text { label = "Szer. chodnika L [m]:"; width = 22; }
                    : edit_box { key = "chodnik_szer_l"; width = 8; }
                }
                
                : row {
                    : text { label = "Szer. chodnika P [m]:"; width = 22; }
                    : edit_box { key = "chodnik_szer_p"; width = 8; }
                }
                
                : row {
                    : text { label = "Odstêp chodnika L [m]:"; width = 22; }
                    : edit_box { key = "odstep_chodnika_l"; width = 8; }
                }
                
                : row {
                    : text { label = "Odstêp chodnika P [m]:"; width = 22; }
                    : edit_box { key = "odstep_chodnika_p"; width = 8; }
                }
                
                : row {
                    : text { label = "Krawê¿nik L (15x30cm):"; width = 22; }
                    : toggle { key = "kraweznik_l"; }
                }
                
                : row {
                    : text { label = "Krawê¿nik P (15x30cm):"; width = 22; }
                    : toggle { key = "kraweznik_p"; }
                }
            }
            
            : boxed_column {
                label = "Warstwy konstrukcyjne pobocza";
                
                : row {
                    : text { label = "Warstwa 1 - nazwa:"; width = 22; }
                    : edit_box { key = "p_warstwa1_nazwa"; width = 20; }
                }
                
                : row {
                    : text { label = "Warstwa 1 - grub.[m]:"; width = 22; }
                    : edit_box { key = "p_warstwa1_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "Warstwa 2 - nazwa:"; width = 22; }
                    : edit_box { key = "p_warstwa2_nazwa"; width = 20; }
                }
                
                : row {
                    : text { label = "Warstwa 2 - grub.[m]:"; width = 22; }
                    : edit_box { key = "p_warstwa2_grub"; width = 8; }
                }
            }
            
            : button {
                label = "Przywróæ domyœlne";
                key = "default_btn";
                width = 20;
                alignment = centered;
            }
            // NOWE - Elementy bezpieczeństwa
            : boxed_column {
                label = "Elementy dodatkowe";
                
                : row {
                    : text { label = "Bariera L:"; width = 15; }
                    : popup_list { 
                        key = "bariera_l"; 
                        width = 12;
                        list = "Brak\nStalowa\nBetonowa";
                    }
                    : text { label = "Bariera P:"; width = 10; }
                    : popup_list { 
                        key = "bariera_p"; 
                        width = 12;
                        list = "Brak\nStalowa\nBetonowa";
                    }
                }
                
                : row {
                    : text { label = "Ekran akust. L:"; width = 15; }
                    : toggle { key = "ekran_l"; }
                    : text { label = "Ekran P:"; width = 10; }
                    : toggle { key = "ekran_p"; }
                }
                
                : row {
                    : text { label = "Wysokość ekranu [m]:"; width = 22; }
                    : edit_box { key = "ekran_wys"; width = 8; }
                }
                
                : row {
                    : text { label = "Kanalizacja:"; width = 15; }
                    : popup_list { 
                        key = "kanalizacja"; 
                        width = 20;
                        list = "Brak\nWpusty\nKolektor";
                    }
                }
            }
            
            // NOWE - przyciski funkcyjne
            : row {
                : button {
                    label = "Przywróć domyślne";
                    key = "default_btn";
                    width = 15;
                }
                : button {
                    label = "Zapisz szablon";
                    key = "save_template";
                    width = 15;
                }
                : button {
                    label = "Wczytaj szablon";
                    key = "load_template";
                    width = 15;
                }
                : button {
                    label = "Eksport CSV";
                    key = "export_csv";
                    width = 12;
                }
            }
        }
        
        : column {
            : boxed_column {
                label = "Warstwy konstrukcyjne jezdni (0 = pomiñ)";
                fixed_height = true;
                
                : row {
                    : text { label = "Nr"; width = 3; }
                    : text { label = "Nazwa warstwy"; width = 25; }
                    : text { label = "Grub.[m]"; width = 8; }
                }
                
                : row {
                    : text { label = "1."; width = 3; }
                    : edit_box { key = "j_warstwa1_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa1_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "2."; width = 3; }
                    : edit_box { key = "j_warstwa2_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa2_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "3."; width = 3; }
                    : edit_box { key = "j_warstwa3_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa3_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "4."; width = 3; }
                    : edit_box { key = "j_warstwa4_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa4_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "5."; width = 3; }
                    : edit_box { key = "j_warstwa5_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa5_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "6."; width = 3; }
                    : edit_box { key = "j_warstwa6_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa6_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "7."; width = 3; }
                    : edit_box { key = "j_warstwa7_nazwa"; width = 25; }
                    : edit_box { key = "j_warstwa7_grub"; width = 8; }
                }
            }
            
            : boxed_column {
                label = "Warstwy konstrukcyjne chodnika (0 = pomiñ)";
                
                : row {
                    : text { label = "Nr"; width = 3; }
                    : text { label = "Nazwa warstwy"; width = 25; }
                    : text { label = "Grub.[m]"; width = 8; }
                }
                
                : row {
                    : text { label = "1."; width = 3; }
                    : edit_box { key = "ch_warstwa1_nazwa"; width = 25; }
                    : edit_box { key = "ch_warstwa1_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "2."; width = 3; }
                    : edit_box { key = "ch_warstwa2_nazwa"; width = 25; }
                    : edit_box { key = "ch_warstwa2_grub"; width = 8; }
                }
                
                : row {
                    : text { label = "3."; width = 3; }
                    : edit_box { key = "ch_warstwa3_nazwa"; width = 25; }
                    : edit_box { key = "ch_warstwa3_grub"; width = 8; }
                }
            }
        }
    }
    
    : text { label = "Uwaga: Wpisz 0 w grubość lub szerokość aby pominąć element"; }
    
    : row {
        : spacer { width = 1; }
        : button {
            label = "Rysuj przekrój";
            key = "accept";
            width = 15;
            is_default = true;
        }
        : button {
            label = "Anuluj";
            key = "cancel";
            width = 12;
            is_cancel = true;
        }
        : spacer { width = 1; }
    }
    
    errtile;
}
