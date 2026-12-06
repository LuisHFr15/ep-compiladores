       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT007.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-DATA2                PIC X(10) VALUE '25/12/2024'.
       01  WRK-DATA3  REDEFINES WRK-DATA2.
           05 WRK-DIA               PIC X(02).
           05 FILLER                PIC X(01).
           05 WRK-MES               PIC X(02).
           05 FILLER                PIC X(01).
           05 WRK-ANO               PIC X(04).
       01  WRK-CNPJ.
           05 WRK-DIGITS            PIC 9(06) VALUE 123456.
           05 WRK-NUM REDEFINES WRK-DIGITS.
              10 WRK-N              PIC 9(01) OCCURS 6 TIMES.
           05 WRK-FIM               PIC X(01) VALUE 'X'.
       01  WRK-STATUS               PIC X(01) VALUE 'N'.
           88 STATUS-NOVO           VALUE 'N'.
           88 STATUS-APROVADO       VALUE 'A' 'B'.
           88 STATUS-FECHADO        VALUE 'F'.
       01  WRK-NOTA                 PIC 9(03) VALUE ZEROS.
           88 NOTA-BAIXA            VALUE 0 THRU 49.
           88 NOTA-MEDIA            VALUE 50 THRU 79.
           88 NOTA-ALTA             VALUE 80 THRU 100.
       01  WRK-TAB.
           05 WRK-ITEM OCCURS 3 TIMES.
              10 WRK-ITEM-VAL       PIC X(01) VALUE 'N'.
                 88 ITEM-ATIVO      VALUE 'S'.
       01  WRK-PACOTE               PIC S9(05)V99 COMP-3 VALUE 123.45.
       01  WRK-BIN                  PIC S9(04) COMP VALUE -12.
       01  WRK-IDX                  PIC 9(01) VALUE 2.

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           DISPLAY WRK-DIA '-' WRK-MES '-' WRK-ANO
           MOVE '01/02/2023' TO WRK-DATA2
           DISPLAY WRK-DIA '-' WRK-MES '-' WRK-ANO
           DISPLAY WRK-N(1) WRK-N(3) WRK-N(6)
           MOVE 7 TO WRK-N(3)
           DISPLAY WRK-DIGITS

           IF STATUS-NOVO
              DISPLAY 'NOVO'
           END-IF
           SET STATUS-APROVADO TO TRUE
           DISPLAY 'STATUS = ' WRK-STATUS
           IF STATUS-APROVADO
              DISPLAY 'APROVADO'
           END-IF
           IF NOT STATUS-FECHADO
              DISPLAY 'NAO FECHADO'
           END-IF
           MOVE 'B' TO WRK-STATUS
           IF STATUS-APROVADO AND NOT STATUS-NOVO
              DISPLAY 'B TAMBEM APROVA'
           END-IF
           SET STATUS-FECHADO TO TRUE
           IF STATUS-FECHADO
              DISPLAY 'FECHADO'
           ELSE
              DISPLAY 'NAO FECHOU'
           END-IF

           MOVE 65 TO WRK-NOTA
           EVALUATE TRUE
              WHEN NOTA-BAIXA DISPLAY 'BAIXA'
              WHEN NOTA-MEDIA DISPLAY 'MEDIA'
              WHEN NOTA-ALTA  DISPLAY 'ALTA'
           END-EVALUATE
           MOVE 100 TO WRK-NOTA
           IF NOTA-ALTA DISPLAY 'ALTA' END-IF
           MOVE 49 TO WRK-NOTA
           IF NOTA-BAIXA DISPLAY 'BAIXA' END-IF
           IF NOTA-MEDIA DISPLAY 'MEDIA' ELSE DISPLAY 'NAO MEDIA' END-IF

           SET ITEM-ATIVO(WRK-IDX) TO TRUE
           DISPLAY WRK-ITEM-VAL(1) WRK-ITEM-VAL(2) WRK-ITEM-VAL(3)
           IF ITEM-ATIVO(2)
              DISPLAY 'ITEM 2 ATIVO'
           END-IF
           IF NOT ITEM-ATIVO(1)
              DISPLAY 'ITEM 1 INATIVO'
           END-IF

           ADD 1.5 TO WRK-PACOTE
           DISPLAY WRK-PACOTE
           ADD 2 TO WRK-BIN
           DISPLAY WRK-BIN
           MOVE 3 TO RETURN-CODE
           STOP RUN.
