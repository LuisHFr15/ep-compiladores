       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT006.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA. *> virgula como ponto decimal
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ-ENT ASSIGN TO 'FEAT006E.dat'
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT ARQ-SAI ASSIGN TO 'FEAT006S.dat'
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ARQ-ENT.
       01  REG-ENT                  PIC X(10).
       FD  ARQ-SAI.
       01  REG-SAI                  PIC X(10).
       WORKING-STORAGE SECTION.
       01  WRK-TRACO                PIC X(12) VALUE ALL '-='.
       01  WRK-PRECO                PIC 9(05)V99 VALUE 123,45. *> valor
       01  WRK-OUTRO                PIC 9(05)V99 VALUE ZEROS.
       01  WRK-I                    PIC 9(03) VALUE ZEROS.
       01  WRK-N                    PIC 9(02) VALUE 3.
       01  WRK-SOMA                 PIC 9(03) VALUE ZEROS.
       01  WRK-PEQ                  PIC 9(02) VALUE ZEROS.

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           DISPLAY WRK-TRACO
           DISPLAY WRK-PRECO
           MOVE 1,237 TO WRK-OUTRO
           DISPLAY WRK-OUTRO
           COMPUTE WRK-OUTRO = WRK-PRECO + 0,55
           DISPLAY WRK-OUTRO

           OPEN OUTPUT ARQ-SAI
           MOVE 'LINHA UM' TO REG-SAI
           WRITE REG-SAI
           CLOSE ARQ-SAI
           OPEN INPUT ARQ-SAI OUTPUT ARQ-ENT
           READ ARQ-SAI
           DISPLAY 'LIDO ' REG-SAI
           MOVE REG-SAI TO REG-ENT
           WRITE REG-ENT
           CLOSE ARQ-SAI ARQ-ENT

           PERFORM 3 TIMES
              ADD 1 TO WRK-SOMA
           END-PERFORM
           DISPLAY 'SOMA APOS 3 TIMES: ' WRK-SOMA
           PERFORM WRK-N TIMES
              ADD 10 TO WRK-SOMA
           END-PERFORM
           DISPLAY 'SOMA APOS WRK-N TIMES: ' WRK-SOMA
           PERFORM 0100-INCREMENTA 2 TIMES
           DISPLAY 'SOMA APOS PARAGRAFO 2 TIMES: ' WRK-SOMA

           PERFORM VARYING WRK-I FROM 1 BY 1 UNTIL WRK-I > 10
              IF WRK-I = 4
                 EXIT PERFORM
              END-IF
              DISPLAY 'I = ' WRK-I
           END-PERFORM
           DISPLAY 'SAIU COM I = ' WRK-I

           MOVE ZEROS TO WRK-I
           PERFORM UNTIL WRK-I >= 5
              ADD 1 TO WRK-I
              IF WRK-I = 2
                 EXIT PERFORM CYCLE
              END-IF
              DISPLAY 'CICLO ' WRK-I
           END-PERFORM

           PERFORM 0200-PARAGRAFO
           DISPLAY 'DEPOIS DO PARAGRAFO'

           ADD 5 TO WRK-PEQ
               SIZE ERROR DISPLAY 'ESTOUROU'
               NOT SIZE ERROR DISPLAY 'CABE'
           END-ADD
           ADD 99 TO WRK-PEQ
               ON SIZE ERROR DISPLAY 'ESTOUROU'
               NOT ON SIZE ERROR DISPLAY 'CABE'
           END-ADD
           STOP RUN.

       0100-INCREMENTA.
           ADD 100 TO WRK-SOMA.

       0200-PARAGRAFO.
           DISPLAY 'ANTES DO EXIT PARAGRAPH'
           IF WRK-SOMA > 0
              EXIT PARAGRAPH
           END-IF
           DISPLAY 'NAO DEVE APARECER'.
