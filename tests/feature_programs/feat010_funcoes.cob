       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT010.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-CHAR                 PIC X(01).
       01  WRK-COD                  PIC 9(03).
       01  WRK-SOMA                 PIC 9(04) VALUE 0.
       01  WRK-RESTO                PIC 9(02).
       01  WRK-NEG                  PIC S9(03) VALUE -7.
       01  WRK-NEGRESTO             PIC S9(02).
       01  WRK-DIAS                 PIC 9(07).
       01  WRK-DATA                 PIC 9(08).
       01  WRK-DATA2                PIC 9(08).
       01  WRK-INT                  PIC S9(03).
       01  WRK-DEC                  PIC S9(03)V99.
       01  WRK-TAM                  PIC 9(03).
       01  WRK-NOME                 PIC X(25) VALUE 'ALGUM NOME'.
       01  WRK-RND                  PIC 9V9(05).
       01  WRK-ALTURA               PIC 9(02) VALUE 20.

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           MOVE 'A' TO WRK-CHAR
           COMPUTE WRK-COD = FUNCTION ORD(WRK-CHAR)
           DISPLAY 'ORD A = ' WRK-COD
           MOVE ' ' TO WRK-CHAR
           COMPUTE WRK-COD = FUNCTION ORD(WRK-CHAR)
           DISPLAY 'ORD ESPACO = ' WRK-COD

           MOVE 123 TO WRK-SOMA
           COMPUTE WRK-RESTO = FUNCTION MOD(WRK-SOMA, 11)
           DISPLAY 'MOD 123 11 = ' WRK-RESTO
           COMPUTE WRK-RESTO = FUNCTION MOD(22, 11)
           DISPLAY 'MOD 22 11 = ' WRK-RESTO
           COMPUTE WRK-NEGRESTO = FUNCTION MOD(WRK-NEG, 5)
           DISPLAY 'MOD -7 5 = ' WRK-NEGRESTO
           COMPUTE WRK-NEGRESTO = FUNCTION MOD(7, -5)
           DISPLAY 'MOD 7 -5 = ' WRK-NEGRESTO
           COMPUTE WRK-NEGRESTO = FUNCTION MOD(-10, -3)
           DISPLAY 'MOD -10 -3 = ' WRK-NEGRESTO

           MOVE 20250115 TO WRK-DATA
           COMPUTE WRK-DIAS = FUNCTION INTEGER-OF-DATE(WRK-DATA)
           DISPLAY 'DIAS 20250115 = ' WRK-DIAS
           MOVE 19700101 TO WRK-DATA2
           COMPUTE WRK-DIAS = FUNCTION INTEGER-OF-DATE(WRK-DATA2)
           DISPLAY 'DIAS 19700101 = ' WRK-DIAS
           MOVE 16010101 TO WRK-DATA2
           COMPUTE WRK-DIAS = FUNCTION INTEGER-OF-DATE(WRK-DATA2)
           DISPLAY 'DIAS 16010101 = ' WRK-DIAS
           MOVE 20000229 TO WRK-DATA2
           COMPUTE WRK-DIAS = FUNCTION INTEGER-OF-DATE(WRK-DATA2)
           DISPLAY 'DIAS 20000229 = ' WRK-DIAS
           COMPUTE WRK-DIAS = FUNCTION INTEGER-OF-DATE(WRK-DATA2)
                            - FUNCTION INTEGER-OF-DATE(WRK-DATA)
           DISPLAY 'DIFERENCA = ' WRK-DIAS

           MOVE 3.7 TO WRK-DEC
           COMPUTE WRK-INT = FUNCTION INTEGER(WRK-DEC)
           DISPLAY 'INTEGER 3.7 = ' WRK-INT
           MOVE -3.2 TO WRK-DEC
           COMPUTE WRK-INT = FUNCTION INTEGER(WRK-DEC)
           DISPLAY 'INTEGER -3.2 = ' WRK-INT
           MOVE -4 TO WRK-DEC
           COMPUTE WRK-INT = FUNCTION INTEGER(WRK-DEC)
           DISPLAY 'INTEGER -4 = ' WRK-INT
           MOVE 0.5 TO WRK-RND
           COMPUTE WRK-INT = 1 + FUNCTION INTEGER(WRK-RND * (WRK-ALTURA
                                                              - 2))
           DISPLAY 'INTEGER EXPR = ' WRK-INT

           COMPUTE WRK-TAM = FUNCTION LENGTH(WRK-NOME)
           DISPLAY 'LENGTH = ' WRK-TAM
           COMPUTE WRK-TAM = FUNCTION LENGTH(WRK-CHAR) + 1
           DISPLAY 'LENGTH + 1 = ' WRK-TAM

           COMPUTE WRK-RND = FUNCTION RANDOM
           IF WRK-RND >= 0 AND WRK-RND < 1
              DISPLAY 'RANDOM OK'
           ELSE
              DISPLAY 'RANDOM ERRO ' WRK-RND
           END-IF
           STOP RUN.
