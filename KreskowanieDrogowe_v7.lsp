;;; -----------------------------------------------------------------------------------
;;; Aplikacja LISP do inteligentnego kreskowania warstw drogowych
;;; Wersja: 7.1 (Naprawiono blad skladniowy)
;;; Autor: AI
;;; Komendy: KRESKUJ_WARSTWE, KRESKUJ_PKT
;;; -----------------------------------------------------------------------------------

;; Funkcja pomocnicza
(defun KD_Hatch_It (target params)
  (if params
    (progn
      (cond
        ((= params "Scieralna") (command "_.-HATCH" "_P" "ANSI31" "_S" 0.1 "_A" 45 target ""))
        ((= params "Wiazaca") (command "_.-HATCH" "_P" "ANSI31" "_S" 0.15 "_A" 45 target ""))
        ((= params "Podbudowa") (command "_.-HATCH" "_P" "ANSI32" "_S" 0.2 "_A" 45 target ""))
        ((= params "Podsypka") (command "_.-HATCH" "_P" "AR-SAND" "_S" 0.15 "_A" 0 target ""))
        ((= params "Kruszywo") (command "_.-HATCH" "_P" "GRAVEL" "_S" 0.1 "_A" 0 target ""))
        ((= params "Humus") (command "_.-HATCH" "_P" "EARTH" "_S" 0.2 "_A" 0 target ""))
        ((= params "Kostka") (command "_.-HATCH" "_P" "AR-HBONE" "_S" 0.02 "_A" 0 target "")))
      (princ (strcat "\nZakreskowano jako: " params)))))

;; === Komenda 1: Kreskowanie przez wskazanie obiektu ===
(defun c:KRESKUJ_WARSTWE ( / *error* ent params old_clayer)
  (defun *error* (msg)
    (if old_clayer (setvar "CLAYER" old_clayer))
    (princ)
  )
  (setq old_clayer (getvar "CLAYER"))
  (if (not (tblsearch "LAYER" "DROGA_Kreskowanie")) (command "_.-LAYER" "_M" "DROGA_Kreskowanie" "_C" "8" "" ""))
  (setvar "CLAYER" "DROGA_Kreskowanie")
  (while (setq ent (car (entsel "\nWskaz zamknieta polilinie (ESC=koniec): ")))
    (initget "Scieralna Wiazaca Podbudowa Podsypka Kruszywo Humus Kostka")
    (setq params (getkword "\nTyp [Scieralna/Wiazaca/Podbudowa/Podsypka/Kruszywo/Humus/Kostka]: "))
    (KD_Hatch_It ent params))
  (setvar "CLAYER" old_clayer)
  (princ "\nZakonczono.")
  (princ)
)

;; === Komenda 2: Kreskowanie przez wskazanie punktu ===
(defun c:KRESKUJ_PKT ( / *error* pt params old_clayer)
  (defun *error* (msg)
    (if old_clayer (setvar "CLAYER" old_clayer))
    (princ)
  )
  (setq old_clayer (getvar "CLAYER"))
  (if (not (tblsearch "LAYER" "DROGA_Kreskowanie")) (command "_.-LAYER" "_M" "DROGA_Kreskowanie" "_C" "8" "" ""))
  (setvar "CLAYER" "DROGA_Kreskowanie")
  (while (setq pt (getpoint "\nWskaz punkt wewnatrz obszaru (ESC=koniec): "))
    (initget "Scieralna Wiazaca Podbudowa Podsypka Kruszywo Humus Kostka")
    (setq params (getkword "\nTyp [Scieralna/Wiazaca/Podbudowa/Podsypka/Kruszywo/Humus/Kostka]: "))
    (KD_Hatch_It pt params))
  (setvar "CLAYER" old_clayer)
  (princ "\nZakonczono.")
  (princ)
)

(princ "\nZaladowano KreskowanieDrogowe v7.1. Komendy: KRESKUJ_WARSTWE, KRESKUJ_PKT.")
(princ)