;;; =====================================================
;;; Program do rysowania przekrojów drogowych w ZWCAD
;;; Wersja: 5.0 - Poprawiona i rozszerzona
;;; =====================================================

;; Zmienne globalne
(setq *przekroj_settings* nil)
(setq *przekroj_templates* nil)
(setq *przekroj_profil* nil)

;; ====================================================================
;; GŁÓWNA FUNKCJA RYSUJĄCA PRZEKRÓJ - KOMPLETNA
;; ====================================================================
;; ====================================================================
;; GŁÓWNA FUNKCJA RYSUJĄCA PRZEKRÓJ - Z DEBUGOWANIEM
;; ====================================================================

(defun rysuj_przekroj (/ x_factor y_factor punkty_glowne punkty_osi 
                       punkty_wymiarowe pt_temp lista_punktow
                       x_current y_teren pt_kraw_top text_size
                       pt_pobocze_start_l pt_pobocze_end_l
                       pt_pobocze_start_p pt_pobocze_end_p 
                       y_current pt_kraw_l pt_kraw_p pt_os)
  
  (princ "\n=== START RYSUJ_PRZEKROJ ===")
  
  ;; Sprawdź czy pt_base istnieje
  (if (not pt_base)
    (progn
      (princ "\nBŁĄD: pt_base jest nil!")
      (exit)
    )
  )
  
  ;; Inicjalizacja zmiennych
  (setq x_factor (/ (get_param "skala_poziom") 100.0))
  (setq y_factor (/ (get_param "skala_pion") 100.0))
  
  (princ (strcat "\nx_factor: " (rtos x_factor 2 4)))
  (princ (strcat "\ny_factor: " (rtos y_factor 2 4)))
  
  (setq punkty_glowne '())
  (setq punkty_osi '())
  (setq punkty_wymiarowe '())
  
  (setq y_teren (cadr pt_base))
  
  (princ "\n1. Inicjalizacja OK")
  
  ;; === LEWA STRONA ===
  
  (setq x_current (car pt_base))
  
  ;; Oblicz początkową pozycję x (skrajna lewa)
  (if (> (get_param "glebokosc_rowu_l") 0)
    (setq x_current (- x_current 
                      (* (+ (get_param "szer_dna_rowu_l")
                            (* 2 (get_param "nachylenie_skarpy") (get_param "glebokosc_rowu_l"))
                            (get_param "szer_pobocza_l")
                            (get_param "odstep_chodnika_l")
                            (get_param "chodnik_szer_l")
                            (if (> (get_param "kraweznik_l") 0) 0.15 0)) 
                         x_factor)))
    (setq x_current (- x_current 
                      (* (+ (get_param "szer_pobocza_l")
                            (get_param "odstep_chodnika_l")
                            (get_param "chodnik_szer_l")
                            (if (> (get_param "kraweznik_l") 0) 0.15 0)) 
                         x_factor)))
  )
  
  (princ "\n2. Obliczenia lewej strony OK")
  
  ;; Górna krawędź lewej skarpy
  (setq pt_temp (list x_current y_teren 0))
  (setq punkty_glowne (append punkty_glowne (list pt_temp)))
  (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  ;; Chodnik lewy
  (if (> (get_param "chodnik_szer_l") 0)
    (progn
      (princ "\n3a. Rysowanie chodnika lewego")
      (setq x_current (+ x_current (* (get_param "chodnik_szer_l") x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      (setq punkty_osi (append punkty_osi (list x_current)))
      
      ;; Rysuj chodnik
      (setq pt_ch_start (list (- x_current (* (get_param "chodnik_szer_l") x_factor))
                              y_teren 0))
      (if warstwy_chodnik
        (rysuj_chodnik pt_ch_start x_factor y_factor "prawa" (get_param "chodnik_szer_l"))
        (princ "\nUwaga: brak warstw chodnika")
      )
      
      ;; Dodaj odstęp dla krawężnika jeśli jest
      (if (> (get_param "kraweznik_l") 0)
        (progn
          (setq x_current (+ x_current (* 0.15 x_factor)))
          (setq pt_temp (list x_current y_teren 0))
          (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
        )
      )
    )
    (princ "\n3b. Brak chodnika lewego")
  )
  
  ;; Odstęp chodnika
  (if (> (get_param "odstep_chodnika_l") 0)
    (progn
      (setq x_current (+ x_current (* (get_param "odstep_chodnika_l") x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
    )
  )
  
  (princ "\n4. Chodniki OK")
  
  ;; Rów lewy (trapezowy)
  (if (> (get_param "glebokosc_rowu_l") 0)
    (progn
      (princ "\n5a. Rysowanie rowu lewego")
      ;; Skarpa wewnętrzna rowu
      (setq x_current (+ x_current 
                        (* (get_param "nachylenie_skarpy") 
                           (get_param "glebokosc_rowu_l") 
                           x_factor)))
      (setq pt_temp (list x_current 
                         (- y_teren (* (get_param "glebokosc_rowu_l") y_factor))
                         0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      
      ;; Dno rowu
      (setq x_current (+ x_current (* (get_param "szer_dna_rowu_l") x_factor)))
      (setq pt_temp (list x_current 
                         (- y_teren (* (get_param "glebokosc_rowu_l") y_factor))
                         0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      
      ;; Skarpa zewnętrzna rowu
      (setq x_current (+ x_current 
                        (* (get_param "nachylenie_skarpy") 
                           (get_param "glebokosc_rowu_l") 
                           x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
    )
    (princ "\n5b. Brak rowu lewego")
  )
  
  ;; Pobocze lewe - początek
  (setq x_current (- (car pt_base) (* (get_param "szer_pobocza_l") x_factor)))
  (setq pt_pobocze_start_l (list x_current y_teren 0))
  (setq punkty_glowne (append punkty_glowne (list pt_pobocze_start_l)))
  (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_pobocze_start_l)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  (princ "\n6. Pobocze lewe OK")
  
  ;; Krawędź jezdni lewa
  (setq x_current (car pt_base))
  (setq y_current (+ y_teren (* (get_param "nachylenie_pobocza") 
                                (get_param "szer_pobocza_l") 
                                y_factor 0.01)))
  (setq pt_kraw_l (list x_current y_current 0))
  (setq pt_pobocze_end_l pt_kraw_l)
  
  ;; Rysuj krawężnik lewy jeśli jest
  (if (and (> (get_param "kraweznik_l") 0) (> (get_param "chodnik_szer_l") 0))
    (progn
      (princ "\n7a. Rysowanie krawężnika lewego")
      (setq pt_kraw_top (rysuj_kraweznik pt_kraw_l x_factor y_factor "lewa"))
    )
    (princ "\n7b. Brak krawężnika lewego")
  )
  
  (setq punkty_glowne (append punkty_glowne (list pt_kraw_l)))
  (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_kraw_l)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  ;; Oś drogi
  (setq x_current (+ (car pt_base) (* (/ (get_param "szer_jezdni") 2.0) x_factor)))
  (setq y_current (+ y_current (* (get_param "nachylenie_jezdni") 
                                  (/ (get_param "szer_jezdni") 2.0) 
                                  y_factor 0.01)))
  (setq pt_os (list x_current y_current 0))
  (setq punkty_glowne (append punkty_glowne (list pt_os)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  (princ "\n8. Oś drogi OK")
  
  ;; === PRAWA STRONA ===
  
  ;; Krawędź jezdni prawa
  (setq x_current (+ (car pt_base) (* (get_param "szer_jezdni") x_factor)))
  (setq y_current (+ y_teren (* (get_param "nachylenie_pobocza") 
                                (get_param "szer_pobocza_p") 
                                y_factor 0.01)))
  (setq pt_kraw_p (list x_current y_current 0))
  (setq pt_pobocze_start_p pt_kraw_p)
  
  ;; Rysuj krawężnik prawy jeśli jest
  (if (and (> (get_param "kraweznik_p") 0) (> (get_param "chodnik_szer_p") 0))
    (progn
      (princ "\n9a. Rysowanie krawężnika prawego")
      (setq pt_kraw_top (rysuj_kraweznik pt_kraw_p x_factor y_factor "prawa"))
    )
    (princ "\n9b. Brak krawężnika prawego")
  )
  
  (setq punkty_glowne (append punkty_glowne (list pt_kraw_p)))
  (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_kraw_p)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  ;; Pobocze prawe - koniec
  (setq x_current (+ x_current (* (get_param "szer_pobocza_p") x_factor)))
  (setq pt_pobocze_end_p (list x_current y_teren 0))
  (setq punkty_glowne (append punkty_glowne (list pt_pobocze_end_p)))
  (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_pobocze_end_p)))
  (setq punkty_osi (append punkty_osi (list x_current)))
  
  (princ "\n10. Pobocze prawe OK")
  
  ;; Odstęp chodnika prawego
  (if (> (get_param "odstep_chodnika_p") 0)
    (progn
      (setq x_current (+ x_current (* (get_param "odstep_chodnika_p") x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
    )
  )
  
  ;; Rów prawy (trapezowy)
  (if (> (get_param "glebokosc_rowu_p") 0)
    (progn
      (princ "\n11a. Rysowanie rowu prawego")
      ;; Skarpa wewnętrzna rowu
      (setq x_current (+ x_current 
                        (* (get_param "nachylenie_skarpy") 
                           (get_param "glebokosc_rowu_p") 
                           x_factor)))
      (setq pt_temp (list x_current 
                         (- y_teren (* (get_param "glebokosc_rowu_p") y_factor))
                         0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      
      ;; Dno rowu
      (setq x_current (+ x_current (* (get_param "szer_dna_rowu_p") x_factor)))
      (setq pt_temp (list x_current 
                         (- y_teren (* (get_param "glebokosc_rowu_p") y_factor))
                         0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      
      ;; Skarpa zewnętrzna rowu
      (setq x_current (+ x_current 
                        (* (get_param "nachylenie_skarpy") 
                           (get_param "glebokosc_rowu_p") 
                           x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_glowne (append punkty_glowne (list pt_temp)))
    )
    (princ "\n11b. Brak rowu prawego")
  )
  
  ;; Dodaj krawężnik dla chodnika prawego jeśli jest
  (if (> (get_param "kraweznik_p") 0)
    (progn
      (setq x_current (+ x_current (* 0.15 x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
    )
  )
  
  ;; Chodnik prawy
  (if (> (get_param "chodnik_szer_p") 0)
    (progn
      (princ "\n12a. Rysowanie chodnika prawego")
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_osi (append punkty_osi (list x_current)))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      
      (if warstwy_chodnik
        (rysuj_chodnik pt_temp x_factor y_factor "prawa" (get_param "chodnik_szer_p"))
        (princ "\nUwaga: brak warstw chodnika")
      )
      
      (setq x_current (+ x_current (* (get_param "chodnik_szer_p") x_factor)))
      (setq pt_temp (list x_current y_teren 0))
      (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      (setq punkty_osi (append punkty_osi (list x_current)))
    )
    (princ "\n12b. Brak chodnika prawego")
  )
  
  ;; Górna krawędź prawej skarpy
  (if (not (> (get_param "glebokosc_rowu_p") 0))
    (progn
      (setq punkty_glowne (append punkty_glowne (list pt_pobocze_end_p)))
    )
  )
  
  (princ "\n13. Geometria kompletna")
  
  ;; Rysuj warstwy konstrukcyjne jezdni
  (princ "\n14. Rysowanie warstw jezdni...")
  (if warstwy_jezdnia
    (rysuj_warstwy_jezdnia pt_kraw_l pt_os pt_kraw_p x_factor y_factor)
    (princ " - brak warstw jezdni")
  )
  
  ;; Rysuj warstwy konstrukcyjne poboczy
  (princ "\n15. Rysowanie warstw poboczy...")
  (if (and pt_pobocze_start_l pt_pobocze_end_l warstwy_pobocze)
    (if (> (get_param "szer_pobocza_l") 0)
      (rysuj_warstwy_pobocze pt_pobocze_start_l pt_pobocze_end_l x_factor y_factor "lewa")
    )
    (princ " - brak warstw pobocza lewego")
  )
  
  (if (and pt_pobocze_start_p pt_pobocze_end_p warstwy_pobocze)
    (if (> (get_param "szer_pobocza_p") 0)
      (rysuj_warstwy_pobocze pt_pobocze_start_p pt_pobocze_end_p x_factor y_factor "prawa")
    )
    (princ " - brak warstw pobocza prawego")
  )
  
  ;; Rysuj główny obrys przekroju
  (princ "\n16. Rysowanie obrysu...")
  (command "_LAYER" "_SET" "PRZEKROJ_GLOWNY" "")
  (if punkty_glowne
    (apply 'command (append '("_PLINE") punkty_glowne '("")))
    (princ " - BŁĄD: brak punktów głównych!")
  )
  
  ;; Rysuj teren istniejący
  (princ "\n17. Rysowanie terenu...")
  (command "_LAYER" "_SET" "TEREN_ISTNIEJACY" "")
  (if (and punkty_glowne (> (length punkty_glowne) 0))
    (command "_LINE" 
      (list (- (car (car punkty_glowne)) (* 2.0 x_factor)) y_teren 0)
      (list (+ (car (last punkty_glowne)) (* 2.0 x_factor)) y_teren 0)
      ""
    )
    (princ " - BŁĄD: brak punktów głównych!")
  )
  
  ;; Rysuj osie
  (princ "\n18. Rysowanie osi...")
  (if punkty_osi
    (rysuj_osie punkty_osi y_teren x_factor y_factor)
    (princ " - BŁĄD: brak punktów osi!")
  )
  
  ;; Dodaj wymiary przy osiach
  (princ "\n19. Dodawanie wymiarów...")
  (if punkty_wymiarowe
    (dodaj_wymiary_przy_osiach punkty_wymiarowe x_factor y_factor)
    (princ " - BŁĄD: brak punktów wymiarowych!")
  )
  
  ;; Rysuj elementy dodatkowe
  (princ "\n20. Rysowanie elementów dodatkowych...")
  
  ;; Rysuj legendę
  (princ "\n21. Rysowanie legendy...")
  (if (and pt_base x_factor y_factor)
    (progn
      (princ "\nParametry legendy OK - rysowanie...")
      (rysuj_legende pt_base x_factor y_factor)
    )
    (princ (strcat "\nBŁĄD legendy - pt_base:" 
                   (if pt_base "OK" "NIL")
                   " x_factor:" 
                   (if x_factor (rtos x_factor 2 2) "NIL")
                   " y_factor:"
                   (if y_factor (rtos y_factor 2 2) "NIL")))
  )
  
  ;; Dodaj tytuł
  (princ "\n22. Dodawanie tytułu...")
  (if (and pt_os text_size)
    (progn
      (setq text_size (* (get_param "wielkosc_tekstu") (/ x_factor 10.0)))
      (command "_LAYER" "_SET" "TEKSTY" "")
      (command "_TEXT" "J" "MC" 
        (list (car pt_os) 
              (+ y_teren (* 3.0 y_factor)) 0)
        (* text_size 1.5) "0" 
        (get_param "tytul_przekroju")
      )
    )
    (princ " - BŁĄD: brak pt_os lub text_size")
  )
  
  (princ "\n=== KONIEC RYSUJ_PRZEKROJ ===\n")
)
  
  ;; ====================================================================
  ;; FUNKCJE POMOCNICZE
  ;; ====================================================================
  
  ;; Funkcja do tworzenia warstwy
  (defun utworz_warstwe (nazwa kolor typ_linii grubosc)
    (if (not (tblsearch "LAYER" nazwa))
      (command "_LAYER" "_NEW" nazwa "_COLOR" kolor nazwa "_LTYPE" typ_linii nazwa "_LWEIGHT" grubosc nazwa "")
      (command "_LAYER" "_SET" nazwa "")
    )
  )
  
  ;; Funkcja pobierająca wartość parametru
  (defun get_param (klucz)
    (cdr (assoc klucz parametry))
  )
  
  ;; ====================================================================
  ;; FUNKCJE EKSPORTU DO CSV
  ;; ====================================================================
  
  (defun eksportuj_do_csv (/ plik nazwa_pliku i warstwa)
    (setq nazwa_pliku (getfiled "Zapisz dane przekroju jako CSV" "" "csv" 1))
    (if nazwa_pliku
      (progn
        (setq plik (open nazwa_pliku "w"))
        
        ;; Nagłówek
        (write-line "ZESTAWIENIE WARSTW KONSTRUKCYJNYCH PRZEKROJU DROGOWEGO" plik)
        (write-line (strcat "Tytul: " (get_param "tytul_przekroju")) plik)
        (write-line "" plik)
        
        ;; Parametry geometryczne
        (write-line "PARAMETRY GEOMETRYCZNE:" plik)
        (write-line (strcat "Szerokosc jezdni:," (rtos (get_param "szer_jezdni") 2 2) ",m") plik)
        (write-line (strcat "Szerokosc pobocza L:," (rtos (get_param "szer_pobocza_l") 2 2) ",m") plik)
        (write-line (strcat "Szerokosc pobocza P:," (rtos (get_param "szer_pobocza_p") 2 2) ",m") plik)
        (write-line "" plik)
        
        ;; Warstwy jezdni
        (write-line "KONSTRUKCJA JEZDNI:" plik)
        (write-line "Nr,Nazwa warstwy,Grubosc [m],Objetosc [m3/mb]" plik)
        (setq i 0)
        (foreach warstwa warstwy_jezdnia
          (setq i (1+ i))
          (write-line (strcat 
            (itoa i) ","
            (car warstwa) ","
            (rtos (cadr warstwa) 2 3) ","
            (rtos (* (get_param "szer_jezdni") (cadr warstwa)) 2 3)
          ) plik)
        )
        (write-line "" plik)
        
        ;; Obliczenia robót ziemnych
        (write-line "ROBOTY ZIEMNE:" plik)
        (if (> (get_param "glebokosc_rowu_l") 0)
          (write-line (strcat "Wykop rowu lewego:,,,"
            (rtos (* (get_param "glebokosc_rowu_l") 
                    (+ (get_param "szer_dna_rowu_l") 
                       (* (get_param "nachylenie_skarpy") (get_param "glebokosc_rowu_l")))) 2 3)
            ",m3/mb") plik)
        )
        (if (> (get_param "glebokosc_rowu_p") 0)
          (write-line (strcat "Wykop rowu prawego:,,,"
            (rtos (* (get_param "glebokosc_rowu_p") 
                    (+ (get_param "szer_dna_rowu_p") 
                       (* (get_param "nachylenie_skarpy") (get_param "glebokosc_rowu_p")))) 2 3)
            ",m3/mb") plik)
        )
        
        (close plik)
        (alert (strcat "Dane wyeksportowano do:\n" nazwa_pliku))
      )
    )
  )
  
  ;; ====================================================================
  ;; FUNKCJE SZABLONÓW
  ;; ====================================================================
  
  (defun zapisz_szablon (/ nazwa)
    (setq nazwa (getstring "\nPodaj nazwę szablonu: "))
    (if (and nazwa (/= nazwa ""))
      (progn
        (if (not *przekroj_templates*) (setq *przekroj_templates* '()))
        (setq *przekroj_templates* 
          (cons (cons nazwa *przekroj_settings*) *przekroj_templates*))
        (alert (strcat "Szablon '" nazwa "' zapisany!"))
      )
    )
  )
  
  (defun wczytaj_szablon (/ lista i wybor)
    (if *przekroj_templates*
      (progn
        (setq lista "")
        (setq i 0)
        (foreach szablon *przekroj_templates*
          (setq i (1+ i))
          (setq lista (strcat lista (itoa i) ". " (car szablon) "\n"))
        )
        (setq wybor (getint (strcat "\nWybierz szablon:\n" lista "\nNumer: ")))
        (if (and wybor (> wybor 0) (<= wybor (length *przekroj_templates*)))
          (progn
            (setq *przekroj_settings* (cdr (nth (1- wybor) *przekroj_templates*)))
            (alert "Szablon wczytany!")
          )
        )
      )
      (alert "Brak zapisanych szablonów!")
    )
  )
  
  ;; ====================================================================
  ;; FUNKCJE PRZECHYŁEK
  ;; ====================================================================
  
  (defun oblicz_przechylke (promien predkosc / przechylka)
    ;; Wzór: i = V²/(127*R) - 0.1
    (setq przechylka (- (/ (* predkosc predkosc) (* 127.0 promien)) 0.1))
    ;; Ograniczenia
    (if (> przechylka 7.0) (setq przechylka 7.0))
    (if (< przechylka 2.0) (setq przechylka 2.0))
    przechylka
  )
  
  ;; ====================================================================
  ;; FUNKCJE ELEMENTÓW DODATKOWYCH
  ;; ====================================================================
  
  (defun rysuj_bariere (pt_start x_factor y_factor strona typ / pt1 pt2)
    (command "_LAYER" "_SET" "BARIERY" "")
    
    (cond
      ;; Bariera stalowa
      ((= typ 1)
        (setq pt1 pt_start)
        (setq pt2 (list (car pt1) (+ (cadr pt1) (* 0.75 y_factor)) 0))
        (command "_LINE" pt1 pt2 "")
        (command "_CIRCLE" pt1 (* 0.05 x_factor))
      )
      
      ;; Bariera betonowa
      ((= typ 2)
        (command "_RECTANGLE" 
          pt_start
          (list ((if (= strona "lewa") - +) (car pt_start) (* 0.50 x_factor))
                (+ (cadr pt_start) (* 0.80 y_factor)) 0))
        (command "_-HATCH" "P" "AR-CONC" (* 0.2 x_factor) "0" "S" "L" "" "")
      )
    )
  )
  
  (defun rysuj_ekran (pt_start x_factor y_factor wysokosc / pt1 pt2)
    (command "_LAYER" "_SET" "EKRANY" "")
    
    ;; Fundament
    (command "_RECTANGLE" 
      (list (- (car pt_start) (* 0.30 x_factor))
            (- (cadr pt_start) (* 0.50 y_factor)) 0)
      (list (+ (car pt_start) (* 0.30 x_factor))
            (cadr pt_start) 0))
    
    ;; Panel
    (command "_RECTANGLE" 
      (list (- (car pt_start) (* 0.10 x_factor))
            (cadr pt_start) 0)
      (list (+ (car pt_start) (* 0.10 x_factor))
            (+ (cadr pt_start) (* wysokosc y_factor)) 0))
  )
  
  (defun rysuj_kanalizacje (pt_start x_factor y_factor typ)
    (command "_LAYER" "_SET" "KANALIZACJA" "")
    
    (cond
      ;; Wpust
      ((= typ 1)
        (command "_RECTANGLE" 
          (list (- (car pt_start) (* 0.25 x_factor))
                (- (cadr pt_start) (* 0.50 y_factor)) 0)
          (list (+ (car pt_start) (* 0.25 x_factor))
                (cadr pt_start) 0))
      )
      
      ;; Kolektor
      ((= typ 2)
        (command "_CIRCLE" 
          (list (car pt_start) 
                (- (cadr pt_start) (* 1.50 y_factor)) 0)
          (* 0.30 x_factor))
      )
    )
  )
  
  ;; ====================================================================
  ;; FUNKCJE DIALOGOWE
  ;; ====================================================================
  
  ;; POPRAWIONA Funkcja zapisująca ustawienia
  (defun zapisz_ustawienia ()
    (setq *przekroj_settings*
      (list
        (cons "tytul_przekroju" (get_tile "tytul_przekroju"))
        (cons "skala_opis" (get_tile "skala_opis"))
        (cons "typ_przekroju" (get_tile "typ_przekroju"))
        (cons "promien_luku" (get_tile "promien_luku"))
        (cons "predkosc_proj" (get_tile "predkosc_proj"))
        (cons "szer_jezdni" (get_tile "szer_jezdni"))
        (cons "szer_pobocza_l" (get_tile "szer_pobocza_l"))
        (cons "szer_pobocza_p" (get_tile "szer_pobocza_p"))
        (cons "nachylenie_jezdni" (get_tile "nachylenie_jezdni"))
        (cons "nachylenie_pobocza" (get_tile "nachylenie_pobocza"))
        (cons "glebokosc_rowu_l" (get_tile "glebokosc_rowu_l"))
        (cons "glebokosc_rowu_p" (get_tile "glebokosc_rowu_p"))
        (cons "szer_dna_rowu_l" (get_tile "szer_dna_rowu_l"))
        (cons "szer_dna_rowu_p" (get_tile "szer_dna_rowu_p"))
        (cons "nachylenie_skarpy" (get_tile "nachylenie_skarpy"))
        (cons "chodnik_szer_l" (get_tile "chodnik_szer_l"))
        (cons "chodnik_szer_p" (get_tile "chodnik_szer_p"))
        (cons "odstep_chodnika_l" (get_tile "odstep_chodnika_l"))
        (cons "odstep_chodnika_p" (get_tile "odstep_chodnika_p"))
        (cons "kraweznik_l" (get_tile "kraweznik_l"))
        (cons "kraweznik_p" (get_tile "kraweznik_p"))
        (cons "bariera_l" (get_tile "bariera_l"))
        (cons "bariera_p" (get_tile "bariera_p"))
        (cons "ekran_l" (get_tile "ekran_l"))
        (cons "ekran_p" (get_tile "ekran_p"))
        (cons "ekran_wys" (get_tile "ekran_wys"))
        (cons "kanalizacja" (get_tile "kanalizacja"))
        (cons "skala_pion" (get_tile "skala_pion"))
        (cons "skala_poziom" (get_tile "skala_poziom"))
        (cons "wielkosc_tekstu" (get_tile "wielkosc_tekstu"))
        ;; Warstwy pobocza
        (cons "p_warstwa1_nazwa" (get_tile "p_warstwa1_nazwa"))
        (cons "p_warstwa1_grub" (get_tile "p_warstwa1_grub"))
        (cons "p_warstwa2_nazwa" (get_tile "p_warstwa2_nazwa"))
        (cons "p_warstwa2_grub" (get_tile "p_warstwa2_grub"))
        ;; Warstwy jezdni
        (cons "j_warstwa1_nazwa" (get_tile "j_warstwa1_nazwa"))
        (cons "j_warstwa1_grub" (get_tile "j_warstwa1_grub"))
        (cons "j_warstwa2_nazwa" (get_tile "j_warstwa2_nazwa"))
        (cons "j_warstwa2_grub" (get_tile "j_warstwa2_grub"))
        (cons "j_warstwa3_nazwa" (get_tile "j_warstwa3_nazwa"))
        (cons "j_warstwa3_grub" (get_tile "j_warstwa3_grub"))
        (cons "j_warstwa4_nazwa" (get_tile "j_warstwa4_nazwa"))
        (cons "j_warstwa4_grub" (get_tile "j_warstwa4_grub"))
        (cons "j_warstwa5_nazwa" (get_tile "j_warstwa5_nazwa"))
        (cons "j_warstwa5_grub" (get_tile "j_warstwa5_grub"))
        (cons "j_warstwa6_nazwa" (get_tile "j_warstwa6_nazwa"))
        (cons "j_warstwa6_grub" (get_tile "j_warstwa6_grub"))
        (cons "j_warstwa7_nazwa" (get_tile "j_warstwa7_nazwa"))
        (cons "j_warstwa7_grub" (get_tile "j_warstwa7_grub"))
        ;; Warstwy chodnika
        (cons "ch_warstwa1_nazwa" (get_tile "ch_warstwa1_nazwa"))
        (cons "ch_warstwa1_grub" (get_tile "ch_warstwa1_grub"))
        (cons "ch_warstwa2_nazwa" (get_tile "ch_warstwa2_nazwa"))
        (cons "ch_warstwa2_grub" (get_tile "ch_warstwa2_grub"))
        (cons "ch_warstwa3_nazwa" (get_tile "ch_warstwa3_nazwa"))
        (cons "ch_warstwa3_grub" (get_tile "ch_warstwa3_grub"))
      )
    )
  )
  
  ;; POPRAWIONA Funkcja wczytująca ustawienia
  (defun wczytaj_ustawienia ()
    (if *przekroj_settings*
      (foreach para *przekroj_settings*
        (if (cdr para)
          (condition-case nil
            (set_tile (car para) (cdr para))
            (error nil)
          )
        )
      )
      (ustaw_domyslne)
    )
  )
  
  ;; Funkcja ustawiająca wartości domyślne
  (defun ustaw_domyslne ()
    ;; Tytuł i skala
    (set_tile "tytul_przekroju" "PRZEKRÓJ KONSTRUKCYJNY DROGI")
    (set_tile "skala_opis" "1:50 / 1:100")
    (set_tile "typ_przekroju" "0")
    (set_tile "promien_luku" "0")
    (set_tile "predkosc_proj" "70")
    
    ;; Geometria
    (set_tile "szer_jezdni" "7.00")
    (set_tile "szer_pobocza_l" "1.50")
    (set_tile "szer_pobocza_p" "1.50")
    (set_tile "nachylenie_jezdni" "2.0")
    (set_tile "nachylenie_pobocza" "6.0")
    
    ;; Odwodnienie
    (set_tile "glebokosc_rowu_l" "0.50")
    (set_tile "glebokosc_rowu_p" "0.50")
    (set_tile "szer_dna_rowu_l" "0.40")
    (set_tile "szer_dna_rowu_p" "0.40")
    (set_tile "nachylenie_skarpy" "1.5")
    
    ;; Chodniki i krawężniki
    (set_tile "chodnik_szer_l" "2.00")
    (set_tile "chodnik_szer_p" "0.00")
    (set_tile "odstep_chodnika_l" "0.00")
    (set_tile "odstep_chodnika_p" "0.00")
    (set_tile "kraweznik_l" "1")
    (set_tile "kraweznik_p" "0")
    
    ;; Elementy dodatkowe
    (set_tile "bariera_l" "0")
    (set_tile "bariera_p" "0")
    (set_tile "ekran_l" "0")
    (set_tile "ekran_p" "0")
    (set_tile "ekran_wys" "4.0")
    (set_tile "kanalizacja" "0")
    
    ;; Warstwy pobocza
    (set_tile "p_warstwa1_nazwa" "Destrukt bitumiczny")
    (set_tile "p_warstwa1_grub" "0.10")
    (set_tile "p_warstwa2_nazwa" "Podbudowa z kruszywa")
    (set_tile "p_warstwa2_grub" "0.15")
    
    ;; Warstwy jezdni
    (set_tile "j_warstwa1_nazwa" "Warstwa ścieralna SMA")
    (set_tile "j_warstwa1_grub" "0.04")
    (set_tile "j_warstwa2_nazwa" "Warstwa wiążąca AC")
    (set_tile "j_warstwa2_grub" "0.06")
    (set_tile "j_warstwa3_nazwa" "Podbudowa zasadnicza AC")
    (set_tile "j_warstwa3_grub" "0.08")
    (set_tile "j_warstwa4_nazwa" "Podbudowa z kruszywa łamanego")
    (set_tile "j_warstwa4_grub" "0.20")
    (set_tile "j_warstwa5_nazwa" "Warstwa mrozoochronna")
    (set_tile "j_warstwa5_grub" "0.25")
    (set_tile "j_warstwa6_nazwa" "Warstwa odsączająca")
    (set_tile "j_warstwa6_grub" "0.15")
    (set_tile "j_warstwa7_nazwa" "Grunt ulepszony")
    (set_tile "j_warstwa7_grub" "0.30")
    
    ;; Warstwy chodnika
    (set_tile "ch_warstwa1_nazwa" "Kostka betonowa")
    (set_tile "ch_warstwa1_grub" "0.08")
    (set_tile "ch_warstwa2_nazwa" "Podsypka cem-piaskowa")
    (set_tile "ch_warstwa2_grub" "0.03")
    (set_tile "ch_warstwa3_nazwa" "Podbudowa z kruszywa")
    (set_tile "ch_warstwa3_grub" "0.15")
    
    ;; Parametry rysunku
    (set_tile "skala_pion" "50")
    (set_tile "skala_poziom" "100")
    (set_tile "wielkosc_tekstu" "2.5")
  )
  
  ;; Funkcja dialogowa do wprowadzania parametrów
  (defun pokaz_dialog (/ dcl_id status i)
    (setq dcl_id (load_dialog "przekroj_drogowy_v50.dcl"))
    
    (if (< dcl_id 0)
      (progn
        (alert "Nie można załadować pliku DCL!")
        (exit)
      )
    )
    
    (if (not (new_dialog "przekroj_dialog" dcl_id))
      (progn
        (alert "Nie można załadować dialogu!")
        (exit)
      )
    )
    
    ;; Wczytaj poprzednie ustawienia lub ustaw domyślne
    (wczytaj_ustawienia)
    
    ;; Akcje przycisków
    (action_tile "default_btn" "(ustaw_domyslne)")
    (action_tile "save_template" "(zapisz_szablon)")
    (action_tile "load_template" "(wczytaj_szablon)")
    (action_tile "export_csv" 
      "(progn
        (zapisz_ustawienia)
        (setq parametry (pobierz_parametry))
        (setq warstwy_jezdnia (pobierz_warstwy_jezdnia))
        (setq warstwy_chodnik (pobierz_warstwy_chodnik))
        (setq warstwy_pobocze (pobierz_warstwy_pobocze))
        (eksportuj_do_csv)
      )"
    )
    
    ;; Obsługa typu przekroju
    (action_tile "typ_przekroju" 
      "(if (= (get_tile \"typ_przekroju\") \"1\")
         (progn
           (mode_tile \"promien_luku\" 0)
           (mode_tile \"predkosc_proj\" 0)
         )
         (progn
           (mode_tile \"promien_luku\" 1)
           (mode_tile \"predkosc_proj\" 1)
         )
       )"
    )
    
    (action_tile "accept" 
      "(progn
        (zapisz_ustawienia)
        (setq parametry (pobierz_parametry))
        (setq warstwy_jezdnia (pobierz_warstwy_jezdnia))
        (setq warstwy_chodnik (pobierz_warstwy_chodnik))
        (setq warstwy_pobocze (pobierz_warstwy_pobocze))
        (done_dialog 1)
      )"
    )
    
    (action_tile "cancel" "(done_dialog 0)")
    
    (setq status (start_dialog))
    (unload_dialog dcl_id)
    status
  )
  
  ;; Funkcja pobierająca parametry z dialogu
  (defun pobierz_parametry ()
    (list
      (cons "tytul_przekroju" (get_tile "tytul_przekroju"))
      (cons "skala_opis" (get_tile "skala_opis"))
      (cons "typ_przekroju" (atoi (get_tile "typ_przekroju")))
      (cons "promien_luku" (atof (get_tile "promien_luku")))
      (cons "predkosc_proj" (atof (get_tile "predkosc_proj")))
      (cons "szer_jezdni" (atof (get_tile "szer_jezdni")))
      (cons "szer_pobocza_l" (atof (get_tile "szer_pobocza_l")))
      (cons "szer_pobocza_p" (atof (get_tile "szer_pobocza_p")))
      (cons "nachylenie_jezdni" (atof (get_tile "nachylenie_jezdni")))
      (cons "nachylenie_pobocza" (atof (get_tile "nachylenie_pobocza")))
      (cons "glebokosc_rowu_l" (atof (get_tile "glebokosc_rowu_l")))
      (cons "glebokosc_rowu_p" (atof (get_tile "glebokosc_rowu_p")))
      (cons "szer_dna_rowu_l" (atof (get_tile "szer_dna_rowu_l")))
      (cons "szer_dna_rowu_p" (atof (get_tile "szer_dna_rowu_p")))
      (cons "nachylenie_skarpy" (atof (get_tile "nachylenie_skarpy")))
      (cons "chodnik_szer_l" (atof (get_tile "chodnik_szer_l")))
      (cons "chodnik_szer_p" (atof (get_tile "chodnik_szer_p")))
      (cons "odstep_chodnika_l" (atof (get_tile "odstep_chodnika_l")))
      (cons "odstep_chodnika_p" (atof (get_tile "odstep_chodnika_p")))
      (cons "kraweznik_l" (atoi (get_tile "kraweznik_l")))
      (cons "kraweznik_p" (atoi (get_tile "kraweznik_p")))
      (cons "bariera_l" (atoi (get_tile "bariera_l")))
      (cons "bariera_p" (atoi (get_tile "bariera_p")))
      (cons "ekran_l" (atoi (get_tile "ekran_l")))
      (cons "ekran_p" (atoi (get_tile "ekran_p")))
      (cons "ekran_wys" (atof (get_tile "ekran_wys")))
      (cons "kanalizacja" (atoi (get_tile "kanalizacja")))
      (cons "skala_pion" (atoi (get_tile "skala_pion")))
      (cons "skala_poziom" (atoi (get_tile "skala_poziom")))
      (cons "wielkosc_tekstu" (atof (get_tile "wielkosc_tekstu")))
    )
  )
  
  ;; Funkcja pobierająca warstwy jezdni
  (defun pobierz_warstwy_jezdnia (/ i nazwa grub lista)
    (setq lista '())
    (setq i 1)
    (repeat 7
      (setq nazwa (get_tile (strcat "j_warstwa" (itoa i) "_nazwa")))
      (setq grub (atof (get_tile (strcat "j_warstwa" (itoa i) "_grub"))))
      (if (> grub 0)
        (setq lista (append lista (list (list nazwa grub))))
      )
      (setq i (1+ i))
    )
    lista
  )
  
  ;; Funkcja pobierająca warstwy chodnika
  (defun pobierz_warstwy_chodnik (/ i nazwa grub lista)
    (setq lista '())
    (setq i 1)
    (repeat 3
      (setq nazwa (get_tile (strcat "ch_warstwa" (itoa i) "_nazwa")))
      (setq grub (atof (get_tile (strcat "ch_warstwa" (itoa i) "_grub"))))
      (if (> grub 0)
        (setq lista (append lista (list (list nazwa grub))))
      )
      (setq i (1+ i))
    )
    lista
  )
  
  ;; NOWA Funkcja pobierająca warstwy pobocza
  (defun pobierz_warstwy_pobocze (/ lista nazwa1 grub1 nazwa2 grub2)
    (setq lista '())
    (setq nazwa1 (get_tile "p_warstwa1_nazwa"))
    (setq grub1 (atof (get_tile "p_warstwa1_grub")))
    (setq nazwa2 (get_tile "p_warstwa2_nazwa"))
    (setq grub2 (atof (get_tile "p_warstwa2_grub")))
    
    (if (> grub1 0)
      (setq lista (append lista (list (list nazwa1 grub1))))
    )
    (if (> grub2 0)
      (setq lista (append lista (list (list nazwa2 grub2))))
    )
    lista
  )
  
  ;; ====================================================================
  ;; FUNKCJE RYSUJĄCE (z wersji 4.0)
  ;; ====================================================================
  
  ;; Funkcja rysująca krawężnik
  (defun rysuj_kraweznik (pt_jezdnia x_factor y_factor strona / 
                          pt_k1 pt_k2 pt_k3 pt_k4 szer_k wys_k)
    (setq szer_k 0.15)
    (setq wys_k (* 2 szer_k))
    
    (command "_LAYER" "_SET" "KRAWEZNIK" "")
    
    (if (= strona "lewa")
      (progn
        (setq pt_k1 (list (car pt_jezdnia) 
                         (- (cadr pt_jezdnia) (* (/ wys_k 2.0) y_factor))
                         0))
        (setq pt_k2 (list (- (car pt_k1) (* szer_k x_factor))
                         (cadr pt_k1)
                         0))
        (setq pt_k3 (list (car pt_k2)
                         (+ (cadr pt_k2) (* wys_k y_factor))
                         0))
        (setq pt_k4 (list (car pt_k1)
                         (cadr pt_k3)
                         0))
      )
      (progn
        (setq pt_k1 (list (car pt_jezdnia) 
                         (- (cadr pt_jezdnia) (* (/ wys_k 2.0) y_factor))
                         0))
        (setq pt_k2 (list (+ (car pt_k1) (* szer_k x_factor))
                         (cadr pt_k1)
                         0))
        (setq pt_k3 (list (car pt_k2)
                         (+ (cadr pt_k2) (* wys_k y_factor))
                         0))
        (setq pt_k4 (list (car pt_k1)
                         (cadr pt_k3)
                         0))
      )
    )
    
    (command "_PLINE" pt_k1 pt_k2 pt_k3 pt_k4 "C")
    (command "_-HATCH" "P" "ANSI31" (* 0.15 x_factor) "45" "S" "L" "" "")
    
    (if (= strona "lewa")
      (list (car pt_k2) (cadr pt_k3) 0)
      (list (car pt_k2) (cadr pt_k3) 0)
    )
  )
  
  ;; Funkcja rysująca chodnik z warstwami konstrukcyjnymi
  (defun rysuj_chodnik (pt_start x_factor y_factor strona szer / 
                        pt1 pt2 pt3 pt4 i warstwa grub_suma)
    (if (> szer 0)
      (progn
        (setq grub_suma 0)
        (setq i 0)
        
        (foreach warstwa warstwy_chodnik
          (setq i (1+ i))
          (command "_LAYER" "_SET" (strcat "CHODNIK_W" (itoa i)) "")
          
          (if (= strona "lewa")
            (progn
              (setq pt1 (list 
                         (car pt_start)
                         (- (cadr pt_start) (* grub_suma y_factor))
                         0))
              (setq pt2 (list 
                         (- (car pt1) (* szer x_factor))
                         (cadr pt1)
                         0))
              (setq pt3 (list 
                         (car pt2)
                         (- (cadr pt2) (* (cadr warstwa) y_factor))
                         0))
              (setq pt4 (list 
                         (car pt1)
                         (cadr pt3)
                         0))
            )
            (progn
              (setq pt1 (list 
                         (car pt_start)
                         (- (cadr pt_start) (* grub_suma y_factor))
                         0))
              (setq pt2 (list 
                         (+ (car pt1) (* szer x_factor))
                         (cadr pt1)
                         0))
              (setq pt3 (list 
                         (car pt2)
                         (- (cadr pt2) (* (cadr warstwa) y_factor))
                         0))
              (setq pt4 (list 
                         (car pt1)
                         (cadr pt3)
                         0))
            )
          )
          
          (command "_PLINE" pt1 pt2 pt3 pt4 "C")
          
          (cond
            ((= i 1) (command "_-HATCH" "P" "NET" (* 0.25 x_factor) "0" "S" "L" "" ""))
            ((= i 2) (command "_-HATCH" "P" "DOTS" (* 0.15 x_factor) "0" "S" "L" "" ""))
            ((= i 3) (command "_-HATCH" "P" "GRAVEL" (* 0.5 x_factor) "0" "S" "L" "" ""))
          )
          
          (setq grub_suma (+ grub_suma (cadr warstwa)))
        )
        
        (if (= strona "lewa") pt2 pt2)
      )
      nil
    )
  )
  
  ;; NOWA Funkcja rysująca warstwy konstrukcyjne pobocza
  (defun rysuj_warstwy_pobocze (pt_start pt_end x_factor y_factor strona /
                                i warstwa grub_suma pt1 pt2 pt3 pt4)
    (if (> (length warstwy_pobocze) 0)
      (progn
        (setq grub_suma 0)
        (setq i 0)
        
        (foreach warstwa warstwy_pobocze
          (setq i (1+ i))
          (command "_LAYER" "_SET" (strcat "POBOCZE_W" (itoa i)) "")
          
          (setq pt1 (list (car pt_start) 
                         (- (cadr pt_start) (* grub_suma y_factor))
                         0))
          (setq pt2 (list (car pt_end)
                         (- (cadr pt_end) (* grub_suma y_factor))
                         0))
          (setq pt3 (list (car pt2)
                         (- (cadr pt2) (* (cadr warstwa) y_factor))
                         0))
          (setq pt4 (list (car pt1)
                         (- (cadr pt1) (* (cadr warstwa) y_factor))
                         0))
          
          (command "_PLINE" pt1 pt2 pt3 pt4 "C")
          
          (cond
            ((= i 1) (command "_-HATCH" "P" "ANSI37" (* 0.35 x_factor) "0" "S" "L" "" ""))
            ((= i 2) (command "_-HATCH" "P" "GRAVEL" (* 0.5 x_factor) "0" "S" "L" "" ""))
          )
          
          (setq grub_suma (+ grub_suma (cadr warstwa)))
        )
      )
    )
  )
  
  ;; Funkcja rysująca warstwy konstrukcyjne jezdni
  (defun rysuj_warstwy_jezdnia (pt_l pt_os pt_p x_factor y_factor /
                                i warstwa grub_suma pt_l_akt pt_os_akt pt_p_akt
                                pt_l_nast pt_os_nast pt_p_nast)
    (setq grub_suma 0)
    (setq i 0)
    (setq pt_l_akt pt_l)
    (setq pt_os_akt pt_os)
    (setq pt_p_akt pt_p)
    
    (foreach warstwa warstwy_jezdnia
      (setq i (1+ i))
      (command "_LAYER" "_SET" (strcat "JEZDNIA_W" (itoa i)) "")
      
      (setq pt_l_nast (list (car pt_l_akt) 
                            (- (cadr pt_l_akt) (* (cadr warstwa) y_factor)) 
                            0))
      (setq pt_os_nast (list (car pt_os_akt) 
                             (- (cadr pt_os_akt) (* (cadr warstwa) y_factor)) 
                             0))
      (setq pt_p_nast (list (car pt_p_akt) 
                           (- (cadr pt_p_akt) (* (cadr warstwa) y_factor)) 
                           0))
      
      (command "_PLINE" pt_l_akt pt_os_akt pt_p_akt pt_p_nast pt_os_nast pt_l_nast "C")
      
      (cond
        ((= i 1) (command "_-HATCH" "P" "ANSI31" (* 0.25 x_factor) "0" "S" "L" "" ""))
        ((= i 2) (command "_-HATCH" "P" "ANSI31" (* 0.25 x_factor) "90" "S" "L" "" ""))
        ((= i 3) (command "_-HATCH" "P" "ANSI37" (* 0.35 x_factor) "0" "S" "L" "" ""))
        ((= i 4) (command "_-HATCH" "P" "GRAVEL" (* 0.5 x_factor) "0" "S" "L" "" ""))
        ((= i 5) (command "_-HATCH" "P" "GRAVEL" (* 0.75 x_factor) "45" "S" "L" "" ""))
        ((= i 6) (command "_-HATCH" "P" "EARTH" (* 1.0 x_factor) "0" "S" "L" "" ""))
        ((= i 7) (command "_-HATCH" "P" "CLAY" (* 1.0 x_factor) "0" "S" "L" "" ""))
      )
      
      (setq pt_l_akt pt_l_nast)
      (setq pt_os_akt pt_os_nast)
      (setq pt_p_akt pt_p_nast)
      (setq grub_suma (+ grub_suma (cadr warstwa)))
    )
  )
  
  ;; Funkcja rysująca osie pionowe
  (defun rysuj_osie (punkty_osi y_teren x_factor y_factor / x_pos y_min y_max)
    (command "_LAYER" "_SET" "OSIE" "")
    (setq y_max (* 2.5 y_factor))
    (setq y_min (* 3.5 y_factor))
    
    (foreach x_pos punkty_osi
      (if (numberp x_pos)
        (command "_LINE" 
          (list x_pos (+ y_teren y_max) 0)
          (list x_pos (- y_teren y_min) 0)
          ""
        )
      )
    )
  )
  
  ;; Funkcja dodająca wymiary przy osiach
  (defun dodaj_wymiary_przy_osiach (punkty_wymiarowe x_factor y_factor / 
                                    dim_y pt1 pt2 odl i)
    (command "_LAYER" "_SET" "WYMIARY" "")
    
    (command "_DIMSCALE" (/ (get_param "skala_poziom") 100.0))
    
    (setq dim_y (- (cadr pt_base) (* 2.5 y_factor)))
    
    (setq i 0)
    (while (< i (1- (length punkty_wymiarowe)))
      (setq pt1 (nth i punkty_wymiarowe))
      (setq pt2 (nth (1+ i) punkty_wymiarowe))
      (setq odl (abs (- (car pt2) (car pt1))))
      
      (if (> odl (* 0.1 x_factor))
        (command "_DIMLINEAR" 
          (list (car pt1) dim_y 0)
          (list (car pt2) dim_y 0)
          (list (/ (+ (car pt1) (car pt2)) 2.0) 
                (- dim_y (* 0.5 y_factor)) 0)
        )
      )
      (setq i (1+ i))
    )
    
    (if (> (length punkty_wymiarowe) 2)
      (command "_DIMLINEAR" 
        (list (car (car punkty_wymiarowe)) (- dim_y (* 1.0 y_factor)) 0)
        (list (car (last punkty_wymiarowe)) (- dim_y (* 1.0 y_factor)) 0)
        (list (/ (+ (car (car punkty_wymiarowe)) (car (last punkty_wymiarowe))) 2.0) 
              (- dim_y (* 1.5 y_factor)) 0)
      )
    )
  )
  
  ;; Funkcja rysująca legendę
  (defun rysuj_legende (pt_base x_factor y_factor / pt_leg y_offset i warstwa text_size wysokosc_legendy)
    (command "_LAYER" "_SET" "LEGENDA" "")
    
    (setq pt_leg (list 
                   (+ (car pt_base) (* 12.0 x_factor))
                   (- (cadr pt_base) (* 1.0 y_factor))
                   0))
    
    (setq wysokosc_legendy (+ 5 
                             (length warstwy_jezdnia) 
                             (length warstwy_chodnik)
                             (length warstwy_pobocze)))
    
    (command "_RECTANGLE" 
      pt_leg
      (list (+ (car pt_leg) (* 10.0 x_factor)) 
            (- (cadr pt_leg) (* wysokosc_legendy y_factor)) 
            0)
    )
    
    (setq text_size (* (get_param "wielkosc_tekstu") (/ x_factor 10.0)))
    
    (command "_TEXT" "J" "MC" 
      (list (+ (car pt_leg) (* 5.0 x_factor)) 
            (+ (cadr pt_leg) (* 0.3 y_factor)) 
            0)
      (* text_size 1.2) "0" "LEGENDA WARSTW KONSTRUKCYJNYCH"
    )
    
    (command "_TEXT" "J" "MC" 
      (list (+ (car pt_leg) (* 5.0 x_factor)) 
            (- (cadr pt_leg) (* 0.3 y_factor)) 
            0)
      (* text_size 0.9) "0" 
      (strcat "Skala: " (get_param "skala_opis"))
    )
    
    (setq y_offset 0.9)
    
    ;; Warstwy jezdni
    (command "_TEXT" "J" "ML" 
      (list (+ (car pt_leg) (* 0.3 x_factor)) 
            (- (cadr pt_leg) (* y_offset y_factor)) 
            0)
      (* text_size 1.0) "0" "KONSTRUKCJA JEZDNI:"
    )
    (setq y_offset (+ y_offset 0.4))
    
    (setq i 0)
    (foreach warstwa warstwy_jezdnia
      (setq i (1+ i))
      (command "_TEXT" "J" "ML" 
        (list (+ (car pt_leg) (* 0.5 x_factor)) 
              (- (cadr pt_leg) (* y_offset y_factor)) 
              0)
        (* text_size 0.8) "0" 
        (strcat (itoa i) ". " (car warstwa) " - gr. " 
                (rtos (* (cadr warstwa) 100) 2 0) " cm")
      )
      (setq y_offset (+ y_offset 0.35))
    )
    
    ;; Warstwy pobocza
    (if (> (length warstwy_pobocze) 0)
      (progn
        (setq y_offset (+ y_offset 0.3))
        (command "_TEXT" "J" "ML" 
          (list (+ (car pt_leg) (* 0.3 x_factor)) 
                (- (cadr pt_leg) (* y_offset y_factor)) 
                0)
          (* text_size 1.0) "0" "KONSTRUKCJA POBOCZA:"
        )
        (setq y_offset (+ y_offset 0.4))
        
        (setq i 0)
        (foreach warstwa warstwy_pobocze
          (setq i (1+ i))
          (command "_TEXT" "J" "ML" 
            (list (+ (car pt_leg) (* 0.5 x_factor)) 
                  (- (cadr pt_leg) (* y_offset y_factor)) 
                  0)
            (* text_size 0.8) "0" 
            (strcat (itoa i) ". " (car warstwa) " - gr. " 
                    (rtos (* (cadr warstwa) 100) 2 0) " cm")
          )
          (setq y_offset (+ y_offset 0.35))
        )
      )
    )
    
    ;; Warstwy chodnika
    (if (or (> (get_param "chodnik_szer_l") 0) (> (get_param "chodnik_szer_p") 0))
      (progn
        (setq y_offset (+ y_offset 0.3))
        (command "_TEXT" "J" "ML" 
          (list (+ (car pt_leg) (* 0.3 x_factor)) 
                (- (cadr pt_leg) (* y_offset y_factor)) 
                0)
          (* text_size 1.0) "0" "KONSTRUKCJA CHODNIKA:"
        )
        (setq y_offset (+ y_offset 0.4))
        
        (setq i 0)
        (foreach warstwa warstwy_chodnik
          (setq i (1+ i))
          (command "_TEXT" "J" "ML" 
            (list (+ (car pt_leg) (* 0.5 x_factor)) 
                  (- (cadr pt_leg) (* y_offset y_factor)) 
                  0)
            (* text_size 0.8) "0" 
            (strcat (itoa i) ". " (car warstwa) " - gr. " 
                    (rtos (* (cadr warstwa) 100) 2 0) " cm")
          )
          (setq y_offset (+ y_offset 0.35))
        )
      )
    )
  )
  
  ;; ====================================================================
  ;; GŁÓWNA FUNKCJA RYSUJĄCA PRZEKRÓJ
  ;; ====================================================================
  
  (defun rysuj_przekroj (/ x_factor y_factor punkty_glowne punkty_osi 
                         punkty_wymiarowe pt_temp lista_punktow
                         x_current y_teren pt_kraw_top text_size
                         pt_pobocze_start_l pt_pobocze_end_l
                         pt_pobocze_start_p pt_pobocze_end_p y_current)
    
    (setq x_factor (/ (get_param "skala_poziom") 100.0))
    (setq y_factor (/ (get_param "skala_pion") 100.0))
    
    (setq punkty_glowne '())
    (setq punkty_osi '())
    (setq punkty_wymiarowe '())
    
    (setq y_teren (cadr pt_base))
    
    ;; === LEWA STRONA ===
    
    (setq x_current (car pt_base))
    
    ;; Oblicz początkową pozycję x (skrajna lewa)
    (if (> (get_param "glebokosc_rowu_l") 0)
      (setq x_current (- x_current 
                        (* (+ (get_param "szer_dna_rowu_l")
                              (* 2 (get_param "nachylenie_skarpy") (get_param "glebokosc_rowu_l"))
                              (get_param "szer_pobocza_l")
                              (get_param "odstep_chodnika_l")
                              (get_param "chodnik_szer_l")
                              (if (> (get_param "kraweznik_l") 0) 0.15 0)) 
                           x_factor)))
      (setq x_current (- x_current 
                        (* (+ (get_param "szer_pobocza_l")
                              (get_param "odstep_chodnika_l")
                              (get_param "chodnik_szer_l")
                              (if (> (get_param "kraweznik_l") 0) 0.15 0)) 
                           x_factor)))
    )
    
    ;; Górna krawędź lewej skarpy
    (setq pt_temp (list x_current y_teren 0))
    (setq punkty_glowne (append punkty_glowne (list pt_temp)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Chodnik lewy
    (if (> (get_param "chodnik_szer_l") 0)
      (progn
        (setq x_current (+ x_current (* (get_param "chodnik_szer_l") x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
        (setq punkty_osi (append punkty_osi (list x_current)))
        
        ;; Rysuj chodnik
        (setq pt_ch_start (list (- x_current (* (get_param "chodnik_szer_l") x_factor))
                                y_teren 0))
        (rysuj_chodnik pt_ch_start x_factor y_factor "prawa" (get_param "chodnik_szer_l"))
        
        ;; Dodaj odstęp dla krawężnika jeśli jest
        (if (> (get_param "kraweznik_l") 0)
          (progn
            (setq x_current (+ x_current (* 0.15 x_factor)))
            (setq pt_temp (list x_current y_teren 0))
            (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
          )
        )
      )
    )
    
    ;; Odstęp chodnika
    (if (> (get_param "odstep_chodnika_l") 0)
      (progn
        (setq x_current (+ x_current (* (get_param "odstep_chodnika_l") x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      )
    )
    
    ;; Rów lewy (trapezowy)
    (if (> (get_param "glebokosc_rowu_l") 0)
      (progn
        ;; Skarpa wewnętrzna rowu
        (setq x_current (+ x_current 
                          (* (get_param "nachylenie_skarpy") 
                             (get_param "glebokosc_rowu_l") 
                             x_factor)))
        (setq pt_temp (list x_current 
                           (- y_teren (* (get_param "glebokosc_rowu_l") y_factor))
                           0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
        
        ;; Dno rowu
        (setq x_current (+ x_current (* (get_param "szer_dna_rowu_l") x_factor)))
        (setq pt_temp (list x_current 
                           (- y_teren (* (get_param "glebokosc_rowu_l") y_factor))
                           0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
        
        ;; Skarpa zewnętrzna rowu
        (setq x_current (+ x_current 
                          (* (get_param "nachylenie_skarpy") 
                             (get_param "glebokosc_rowu_l") 
                             x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      )
    )
    
    ;; Pobocze lewe - początek
    (setq x_current (- (car pt_base) (* (get_param "szer_pobocza_l") x_factor)))
    (setq pt_pobocze_start_l (list x_current y_teren 0))
    (setq punkty_glowne (append punkty_glowne (list pt_pobocze_start_l)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_pobocze_start_l)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Krawędź jezdni lewa
    (setq x_current (car pt_base))
    (setq y_current (+ y_teren (* (get_param "nachylenie_pobocza") 
                                  (get_param "szer_pobocza_l") 
                                  y_factor 0.01)))
    (setq pt_kraw_l (list x_current y_current 0))
    (setq pt_pobocze_end_l pt_kraw_l)
    
    ;; Rysuj krawężnik lewy jeśli jest
    (if (and (> (get_param "kraweznik_l") 0) (> (get_param "chodnik_szer_l") 0))
      (progn
        (setq pt_kraw_top (rysuj_kraweznik pt_kraw_l x_factor y_factor "lewa"))
      )
    )
    
    (setq punkty_glowne (append punkty_glowne (list pt_kraw_l)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_kraw_l)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Oś drogi
    (setq x_current (+ (car pt_base) (* (/ (get_param "szer_jezdni") 2.0) x_factor)))
    (setq y_current (+ y_current (* (get_param "nachylenie_jezdni") 
                                    (/ (get_param "szer_jezdni") 2.0) 
                                    y_factor 0.01)))
    (setq pt_os (list x_current y_current 0))
    (setq punkty_glowne (append punkty_glowne (list pt_os)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; === PRAWA STRONA ===
    
    ;; Krawędź jezdni prawa
    (setq x_current (+ (car pt_base) (* (get_param "szer_jezdni") x_factor)))
    (setq y_current (+ y_teren (* (get_param "nachylenie_pobocza") 
                                  (get_param "szer_pobocza_p") 
                                  y_factor 0.01)))
    (setq pt_kraw_p (list x_current y_current 0))
    (setq pt_pobocze_start_p pt_kraw_p)
    
    ;; Rysuj krawężnik prawy jeśli jest
    (if (and (> (get_param "kraweznik_p") 0) (> (get_param "chodnik_szer_p") 0))
      (progn
        (setq pt_kraw_top (rysuj_kraweznik pt_kraw_p x_factor y_factor "prawa"))
      )
    )
    
    (setq punkty_glowne (append punkty_glowne (list pt_kraw_p)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_kraw_p)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Pobocze prawe - koniec
    (setq x_current (+ x_current (* (get_param "szer_pobocza_p") x_factor)))
    (setq pt_pobocze_end_p (list x_current y_teren 0))
    (setq punkty_glowne (append punkty_glowne (list pt_pobocze_end_p)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_pobocze_end_p)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Odstęp chodnika prawego
    (if (> (get_param "odstep_chodnika_p") 0)
      (progn
        (setq x_current (+ x_current (* (get_param "odstep_chodnika_p") x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      )
    )
    
    ;; Rów prawy (trapezowy)
    (if (> (get_param "glebokosc_rowu_p") 0)
      (progn
        ;; Skarpa wewnętrzna rowu
        (setq x_current (+ x_current 
                          (* (get_param "nachylenie_skarpy") 
                             (get_param "glebokosc_rowu_p") 
                             x_factor)))
        (setq pt_temp (list x_current 
                           (- y_teren (* (get_param "glebokosc_rowu_p") y_factor))
                           0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
        
        ;; Dno rowu
        (setq x_current (+ x_current (* (get_param "szer_dna_rowu_p") x_factor)))
        (setq pt_temp (list x_current 
                           (- y_teren (* (get_param "glebokosc_rowu_p") y_factor))
                           0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
        
        ;; Skarpa zewnętrzna rowu
        (setq x_current (+ x_current 
                          (* (get_param "nachylenie_skarpy") 
                             (get_param "glebokosc_rowu_p") 
                             x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_glowne (append punkty_glowne (list pt_temp)))
      )
    )
    
    ;; Dodaj krawężnik dla chodnika prawego jeśli jest
    (if (> (get_param "kraweznik_p") 0)
      (progn
        (setq x_current (+ x_current (* 0.15 x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
      )
    )
    
    ;; Chodnik prawy
    (if (> (get_param "chodnik_szer_p") 0)
      (progn
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_osi (append punkty_osi (list x_current)))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
        
        (rysuj_chodnik pt_temp x_factor y_factor "prawa" (get_param "chodnik_szer_p"))
        
        (setq x_current (+ x_current (* (get_param "chodnik_szer_p") x_factor)))
        (setq pt_temp (list x_current y_teren 0))
        (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
        (setq punkty_osi (append punkty_osi (list x_current)))
      )
    )
    
    ;; Górna krawędź prawej skarpy
    (setq punkty_glowne (append punkty_glowne (list pt_temp)))
    (setq punkty_wymiarowe (append punkty_wymiarowe (list pt_temp)))
    (setq punkty_osi (append punkty_osi (list x_current)))
    
    ;; Rysuj warstwy konstrukcyjne jezdni
    (rysuj_warstwy_jezdnia pt_kraw_l pt_os pt_kraw_p x_factor y_factor)
    
    ;; Rysuj warstwy konstrukcyjne poboczy
    (rysuj_warstwy_pobocze pt_pobocze_start_l pt_pobocze_end_l x_factor y_factor "lewa")
    (rysuj_warstwy_pobocze pt_pobocze_start_p pt_pobocze_end_p x_factor y_factor "prawa")
    
    ;; Rysuj główny obrys przekroju
    (command "_LAYER" "_SET" "PRZEKROJ_GLOWNY" "")
    (apply 'command (append '("_PLINE") punkty_glowne '("")))
    
    ;; Rysuj teren istniejący
    (command "_LAYER" "_SET" "TEREN_ISTNIEJACY" "")
    (command "_LINE" 
      (list (- (car (car punkty_glowne)) (* 2.0 x_factor)) y_teren 0)
      (list (+ (car (last punkty_glowne)) (* 2.0 x_factor)) y_teren 0)
      ""
    )
    
    ;; Rysuj osie
    (rysuj_osie punkty_osi y_teren x_factor y_factor)
    
    ;; Dodaj wymiary przy osiach
    (dodaj_wymiary_przy_osiach punkty_wymiarowe x_factor y_factor)
    
    ;; DODAJ NA KOŃCU FUNKCJI (przed rysowaniem legendy):
    
    ;; Rysuj elementy dodatkowe - BARIERY
    (if (and (> (get_param "bariera_l") 0) pt_pobocze_end_l)
      (rysuj_bariere 
        (list (- (car pt_pobocze_end_l) (* 0.5 x_factor))
              (cadr pt_pobocze_end_l) 0)
        x_factor y_factor "lewa" (get_param "bariera_l"))
    )
    
    (if (and (> (get_param "bariera_p") 0) pt_pobocze_end_p)
      (rysuj_bariere 
        (list (+ (car pt_pobocze_end_p) (* 0.5 x_factor))
              (cadr pt_pobocze_end_p) 0)
        x_factor y_factor "prawa" (get_param "bariera_p"))
    )
    ;; Rysuj legendę
    (rysuj_legende pt_base x_factor y_factor)
    
    (setq text_size (* (get_param "wielkosc_tekstu") (/ x_factor 10.0)))
    
    ;; Dodaj tytuł z okna dialogowego
    (command "_LAYER" "_SET" "TEKSTY" "")
    (command "_TEXT" "J" "MC" 
      (list (car pt_os) 
            (+ y_teren (* 3.0 y_factor)) 0)
      (* text_size 1.5) "0" 
      (get_param "tytul_przekroju")
    )
    
    ;; Dodaj opisy osi
    (command "_TEXT" "J" "BC" 
      (list (car pt_os) 
            (+ y_teren (* 2.3 y_factor)) 0)
      (* text_size 0.8) "0" "OŚ DROGI"
    )
  )
    
    ;; Rysuj elementy dodatkowe - EKRANY
    (if (= (get_param "ekran_l") 1)
      (rysuj_ekran 
        (list (- (car pt_base) (* (+ (get_param "szer_pobocza_l") 
                                     (get_param "chodnik_szer_l") 3.0) x_factor))
              y_teren 0)
        x_factor y_factor (get_param "ekran_wys"))
    )
    
    (if (= (get_param "ekran_p") 1)
      (rysuj_ekran 
        (list (+ (car pt_base) (* (+ (get_param "szer_jezdni")
                                     (get_param "szer_pobocza_p")
                                     (get_param "chodnik_szer_p") 3.0) x_factor))
              y_teren 0)
        x_factor y_factor (get_param "ekran_wys"))
    )
    
    ;; Rysuj elementy dodatkowe - KANALIZACJA
    (if (> (get_param "kanalizacja") 0)
      (cond
        ;; Wpusty
        ((= (get_param "kanalizacja") 1)
          (rysuj_kanalizacje 
            (list (car pt_base) y_teren 0)
            x_factor y_factor 1)
          (rysuj_kanalizacje 
            (list (+ (car pt_base) (* (get_param "szer_jezdni") x_factor))
                  y_teren 0)
            x_factor y_factor 1)
        )
        
        ;; Kolektor
        ((= (get_param "kanalizacja") 2)
          (rysuj_kanalizacje 
            (list (+ (car pt_base) (* (/ (get_param "szer_jezdni") 2.0) x_factor))
                  y_teren 0)
            x_factor y_factor 2)
        )
      )
    )
    
    ;; Rysuj legendę
    (rysuj_legende pt_base x_factor y_factor)
    
    ;; Dodaj tytuł
    (setq text_size (* (get_param "wielkosc_tekstu") (/ x_factor 10.0)))
    (command "_LAYER" "_SET" "TEKSTY" "")
    (command "_TEXT" "J" "MC" 
      (list (+ (car pt_base) (* (/ (get_param "szer_jezdni") 2.0) x_factor))
            (+ y_teren (* 3.0 y_factor)) 0)
      (* text_size 1.5) "0" 
      (get_param "tytul_przekroju")
    )
  )
  
  ;; ====================================================================
  ;; GŁÓWNY PROGRAM
  ;; ====================================================================
  
  ;; Twórz warstwy
  (utworz_warstwe "PRZEKROJ_GLOWNY" "7" "Continuous" "0.35")
  (utworz_warstwe "TEREN_ISTNIEJACY" "7" "DASHED" "0.18")
  (utworz_warstwe "WYMIARY" "7" "Continuous" "0.18")
  (utworz_warstwe "TEKSTY" "7" "Continuous" "0.18")
  (utworz_warstwe "KRAWEZNIK" "7" "Continuous" "0.30")
  (utworz_warstwe "OSIE" "7" "CENTER" "0.13")
  (utworz_warstwe "LEGENDA" "7" "Continuous" "0.18")
  (utworz_warstwe "BARIERY" "1" "Continuous" "0.25")
  (utworz_warstwe "EKRANY" "4" "Continuous" "0.25")
  (utworz_warstwe "KANALIZACJA" "5" "Continuous" "0.25")
  
  ;; Warstwy jezdni
  (setq i 1)
  (repeat 7
    (utworz_warstwe (strcat "JEZDNIA_W" (itoa i)) "7" "Continuous" "0.25")
    (setq i (1+ i))
  )
  
  ;; Warstwy chodnika
  (setq i 1)
  (repeat 3
    (utworz_warstwe (strcat "CHODNIK_W" (itoa i)) "7" "Continuous" "0.25")
    (setq i (1+ i))
  )
  
  ;; Warstwy pobocza
  (setq i 1)
  (repeat 2
    (utworz_warstwe (strcat "POBOCZE_W" (itoa i)) "7" "Continuous" "0.25")
    (setq i (1+ i))
  )
  
  ;; Wyświetl dialog
  (if (= (pokaz_dialog) 1)
    (progn
      ;; Sprawdź czy zastosować przechyłkę
      (if (= (get_param "typ_przekroju") 1)
        (progn
          (setq przechylka (oblicz_przechylke 
                            (get_param "promien_luku")
                            (get_param "predkosc_proj")))
          (princ (strcat "\nObliczona przechyłka: " (rtos przechylka 2 1) "%"))
          (setq parametry 
            (subst (cons "nachylenie_jezdni" przechylka)
                   (assoc "nachylenie_jezdni" parametry)
                   parametry))
        )
      )
      
      ;; Pobierz punkt bazowy
      (setq pt_base (getpoint "\nWskaż punkt wstawienia przekroju (oś jezdni): "))
      
      (if pt_base
        (progn
          (princ "\nRysuję przekrój drogowy...")
          (rysuj_przekroj)
          (princ "\nPrzekrój został narysowany pomyślnie!")
          
          ;; Zapytaj o eksport
          (initget "Tak Nie")
          (if (= (getkword "\nCzy wyeksportować dane do CSV? [Tak/Nie] <Nie>: ") "Tak")
            (eksportuj_do_csv)
          )
        )
        (princ "\nAnulowano - nie wskazano punktu.")
      )
    )
    (princ "\nAnulowano dialog.")
  )
  
  ;; Przywróć ustawienia
  (setvar "OSMODE" old_osmode)
  (princ)
)

;; ====================================================================
;; DODATKOWE KOMENDY
;; ====================================================================

(defun c:PRZEKROJ-SZABLON ()
  (wczytaj_szablon)
  (princ)
)

(defun c:PRZEKROJ-EKSPORT ()
  (if parametry
    (eksportuj_do_csv)
    (alert "Najpierw narysuj przekrój!")
  )
  (princ)
)

;; Automatyczne ładowanie
(princ "\nProgram do rysowania przekrojów drogowych v5.0 załadowany.")
(princ "\nDostępne komendy:")
(princ "\n  PRZEKROJ - główny program")
(princ "\n  PRZEKROJ-SZABLON - zarządzanie szablonami")
(princ "\n  PRZEKROJ-EKSPORT - eksport do CSV")
(princ)
