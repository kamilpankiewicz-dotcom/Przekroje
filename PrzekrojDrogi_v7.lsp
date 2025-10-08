;;; -----------------------------------------------------------------------------------
;;; Aplikacja LISP do rysowania parametrycznego przekroju drogi
;;; Wersja: 7.2 (Stabilna - Poprawiona obsluga bledow i przywracania DIMSTYLE)
;;; Autor: AI
;;; Komenda: PRZEKROJ_DROGI (lub skrot: PRZEKROJ)
;;; Wymaga pliku: droga_dialog_v6.dcl
;;; -----------------------------------------------------------------------------------

;; === BEZKONFLIKTOWE FUNKCJE POMOCNICZE z prefiksem PD_ ===
(defun PD_utworz_warstwe (nazwa kolor ltype) (if (not (tblsearch "LAYER" nazwa)) (command "_.-LAYER" "_M" nazwa "_C" kolor nazwa "_L" ltype nazwa "")))
(defun PD_parse_dims (dim_str / pos) (if (and dim_str (setq pos (vl-string-search "x" dim_str))) (list (atof (substr dim_str 1 pos)) (atof (substr dim_str (+ pos 2)))) '(0.0 0.0)))
(defun PD_entmake_pline (pt_list layer is_closed) (entmake (append (list '(0 . "LWPOLYLINE") '(100 . "AcDbEntity") (cons 8 layer) '(100 . "AcDbPolyline") (cons 90 (length pt_list)) (cons 70 (if is_closed 1 0))) (mapcar '(lambda (pt) (cons 10 pt)) pt_list))))
(defun PD_entmake_text (p_wstawienia tekst wys just layer styl)
  (entmake (list '(0 . "TEXT") (cons 10 p_wstawienia) (cons 40 wys) '(50 . 0.0) (cons 1 tekst) (cons 8 layer) (cons 7 styl) (cons 72 (cdr (assoc (substr just 1 1) '(("L" . 0) ("C" . 1) ("R" . 2))))) (cons 73 (cdr (assoc (substr just 2 1) '(("B" . 1) ("M" . 2) ("T" . 3))))))))

(defun C:PRZEKROJ_DROGI ( / *error* dcl_id result pt_ins old_vars var_list i skala_rysunku skala_opisu
                         szer_pol_jezdni spadek_jezdni szer_pobocza spadek_pobocza wym_adnotacyjne
                         chodnik_config szer_chodnika gr_kostki gr_podsypki_chodnik wyniesienie_kraw wym_kraweznika wym_obrzeza
                         gr_warstwy op_warstwy rysuj_os rysuj_wymiary rysuj_legende rysuj_etykiety p_os_gora opis_mnoznik
                         punkty_prawe punkty_lewe max_y poziom_etykiet)

  (defun PD_setup_environment ()
    (if (not (tblsearch "LTYPE" "CENTER")) (command "_.-LINETYPE" "_L" "CENTER" "" ""))
    (if (not (tblsearch "STYLE" "DROGA_STYL")) (entmake '((0 . "STYLE") (100 . "AcDbSymbolTableRecord") (100 . "AcDbTextStyleTableRecord") (2 . "DROGA_STYL") (70 . 0) (40 . 0.0) (41 . 1.0) (50 . 0.0) (71 . 0) (42 . 2.5) (3 . "simplex.shx"))))
  )
  (defun PD_rysuj_elementy_betonowe (strona p_start / mnoznik elem_dims p1 p2 p3 p4)
    (setq mnoznik (if (= strona "Prawa") 1.0 -1.0))
    (if (equal p_start (cdr (assoc "jezdnia_end" (if (= strona "Prawa") punkty_prawe punkty_lewe))) 0.001) (setq elem_dims (PD_parse_dims wym_kraweznika)) (setq elem_dims (PD_parse_dims wym_obrzeza)))
    (setq p1 p_start) (setq p2 (list (car p1) (+ (cadr p1) wyniesienie_kraw))) (setq p3 (list (+ (car p2) (* mnoznik (car elem_dims))) (cadr p2))) (setq p4 (list (car p3) (- (cadr p3) (cadr elem_dims))))
    (PD_entmake_pline (list (mapcar '+ pt_ins p1) (mapcar '+ pt_ins p2) (mapcar '+ pt_ins p3) (mapcar '+ pt_ins p4)) "DROGA_ElementyBetonowe" T) p3
  )
  (defun PD_rysuj_strone (strona / mnoznik p_jezdnia_kraw p_gorny_lewy p_gorny_prawy gr p_start_pobocza p_pobocze_kraw p_chodnik_start p_chodnik_end punkty_kluczowe)
    (setq mnoznik (if (= strona "Prawa") 1.0 -1.0)) (setq p_jezdnia_kraw (list (* mnoznik szer_pol_jezdni) (- (* szer_pol_jezdni spadek_jezdni)))) (setq punkty_kluczowe (list (cons "jezdnia_end" p_jezdnia_kraw)))
    (setq p_gorny_lewy '(0 0)) (setq p_gorny_prawy p_jezdnia_kraw)
    (foreach gr gr_warstwy (if (> gr 0.001) (progn (setq p_dolny_lewy (list (car p_gorny_lewy) (- (cadr p_gorny_lewy) gr))) (setq p_dolny_prawy (list (car p_gorny_prawy) (- (cadr p_gorny_prawy) gr))) (PD_entmake_pline (list (mapcar '+ pt_ins p_gorny_lewy) (mapcar '+ pt_ins p_gorny_prawy) (mapcar '+ pt_ins p_dolny_prawy) (mapcar '+ pt_ins p_dolny_lewy)) "DROGA_Kontur" T) (setq p_gorny_lewy p_dolny_lewy p_gorny_prawy p_dolny_prawy))))
    (if (or (= chodnik_config "oba") (and (= chodnik_config "prawy") (= strona "Prawa")) (and (= chodnik_config "lewy") (= strona "Lewa")))
      (progn (setq p_chodnik_start (PD_rysuj_elementy_betonowe strona p_jezdnia_kraw)) (setq punkty_kluczowe (append punkty_kluczowe (list (cons "chodnik_start" p_chodnik_start)))) (setq p_chodnik_end (list (+ (car p_chodnik_start) (* mnoznik szer_chodnika)) (cadr p_chodnik_start)))
        (PD_entmake_pline (list (mapcar '+ pt_ins p_chodnik_start) (mapcar '+ pt_ins (list (car p_chodnik_end) (cadr p_chodnik_start))) (mapcar '+ pt_ins (list (car p_chodnik_end) (- (cadr p_chodnik_end) gr_kostki))) (mapcar '+ pt_ins (list (car p_chodnik_start) (- (cadr p_chodnik_start) gr_kostki)))) "DROGA_Chodnik" T)
        (PD_entmake_pline (list (mapcar '+ pt_ins (list (car p_chodnik_start) (- (cadr p_chodnik_start) gr_kostki))) (mapcar '+ pt_ins (list (car p_chodnik_end) (- (cadr p_chodnik_end) gr_kostki))) (mapcar '+ pt_ins (list (car p_chodnik_end) (- (cadr p_chodnik_end) gr_kostki gr_podsypki_chodnik))) (mapcar '+ pt_ins (list (car p_chodnik_start) (- (cadr p_chodnik_start) gr_kostki gr_podsypki_chodnik)))) "DROGA_Chodnik" T)
        (setq punkty_kluczowe (append punkty_kluczowe (list (cons "chodnik_end" p_chodnik_end)))) (setq p_start_pobocza (PD_rysuj_elementy_betonowe strona p_chodnik_end)))
      (setq p_start_pobocza p_jezdnia_kraw))
    (setq punkty_kluczowe (append punkty_kluczowe (list (cons "pobocze_start" p_start_pobocza))))
    (setq p_pobocze_kraw (list (+ (car p_start_pobocza) (* mnoznik szer_pobocza)) (- (cadr p_start_pobocza) (* szer_pobocza spadek_pobocza))))
    (setq punkty_kluczowe (append punkty_kluczowe (list (cons "pobocze_end" p_pobocze_kraw))))
    (PD_entmake_pline (list (mapcar '+ pt_ins p_start_pobocza) (mapcar '+ pt_ins p_pobocze_kraw)) "DROGA_Kontur" nil) (PD_entmake_pline (list (mapcar '+ pt_ins p_pobocze_kraw) (polar (mapcar '+ pt_ins p_pobocze_kraw) (+ (* 1.5 pi) (* mnoznik (/ pi 3.0))) (* szer_pobocza 0.75))) "DROGA_Kontur" nil)
    punkty_kluczowe
  )
  
  (defun *error* (msg)
    (if (and old_vars (> (length old_vars) 0))
      (mapcar '(lambda (var) (setvar (car var) (cdr var))) old_vars)
    )
    (if (tblsearch "DIMSTYLE" "Standard") (setvar "DIMSTYLE" "Standard")) ; Bezpieczne przywrocenie
    (if (and dcl_id (> dcl_id 0)) (unload_dialog dcl_id))
    (if (not (wcmatch (strcase msg) "*QUIT,*CANCEL*")) (princ (strcat "\nBlad: " msg)))
    (princ)
  )
  (setq szer_pol_jezdni 2.75 spadek_jezdni 2.0 szer_pobocza 1.0 spadek_pobocza 4.0 skala_rysunku 1.0 skala_opisu 100.0 wym_adnotacyjne "1" chodnik_config "brak" szer_chodnika 2.0 gr_kostki 0.08 gr_podsypki_chodnik 0.04 wyniesienie_kraw 0.12)
  (setq gr_warstwy '(0.05 0.06 0.07 0.20 0.30)) (setq op_warstwy '("Warstwa scieralna" "Warstwa wiazaca" "Podbudowa zasadnicza" "Podbudowa pomocnicza" "Dolna podb. pom.")) (setq rysuj_os "1" rysuj_wymiary "1" rysuj_legende "1" rysuj_etykiety "1")
  (setq dcl_path (findfile "droga_dialog_v6.dcl")) (if (not dcl_path) (progn (alert "Nie mozna znalezc pliku 'droga_dialog_v6.dcl'!") (exit)))
  (setq dcl_id (load_dialog dcl_path)) (if (not (new_dialog "przekroj_drogi_dialog" dcl_id)) (exit))
  (set_tile "szer_pol_jezdni" (rtos szer_pol_jezdni 2 2)) (set_tile "spadek_jezdni" (rtos spadek_jezdni 2 2)) (set_tile "szer_pobocza" (rtos szer_pobocza 2 2)) (set_tile "spadek_pobocza" (rtos spadek_pobocza 2 2)) (set_tile "skala_rysunku" (rtos skala_rysunku 2 2)) (set_tile "skala_opisu" (rtos skala_opisu 2 0)) (set_tile "wym_adnotacyjne" wym_adnotacyjne)
  (set_tile "chodnik_brak" "1") (set_tile "szer_chodnika" (rtos szer_chodnika 2 2)) (set_tile "gr_kostki" (rtos gr_kostki 2 2)) (set_tile "gr_podsypki_chodnik" (rtos gr_podsypki_chodnik 2 2)) (set_tile "wyniesienie_kraw" (rtos wyniesienie_kraw 2 2)) (set_tile "wym_kraweznika" 