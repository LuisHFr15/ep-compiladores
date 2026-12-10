       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT002.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-A                PIC S9(05)V99 VALUE 7.
       01  WRK-B                PIC S9(05)V99 VALUE ZERO.
       01  WRK-C                PIC S9(05)V99 VALUE 123.
       01  WRK-TXT              PIC X(14).
       01  WRK-N1               PIC S9(07)V9(4).
       01  WRK-N2               PIC 9(03)V9.
       01  WRK-N3               PIC S9(05).
       01  WRK-DIV              PIC 9(03).

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           DIVIDE WRK-A BY WRK-B GIVING WRK-C
           DISPLAY 'DIVIDE POR ZERO: ' WRK-C
           COMPUTE WRK-C = WRK-A / WRK-B
           DISPLAY 'COMPUTE POR ZERO: ' WRK-C
           DIVIDE WRK-B INTO WRK-A
           DISPLAY 'DIVIDE INTO ZERO: ' WRK-A
           DIVIDE WRK-A BY WRK-B GIVING WRK-C REMAINDER WRK-DIV
               ON SIZE ERROR DISPLAY 'ESTOURO NA DIVISAO'
               NOT ON SIZE ERROR DISPLAY 'SEM ESTOURO'
           END-DIVIDE
           DISPLAY 'DEPOIS: ' WRK-C ' ' WRK-DIV

           MOVE '12,5' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE '  -3,25' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE '+7' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE '1.234,5' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE 'ABC' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE ' 007 ' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE SPACES TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE '99999999,9999' TO WRK-TXT
           PERFORM 0100-CONVERTER
           MOVE '-0,0001' TO WRK-TXT
           PERFORM 0100-CONVERTER

           ACCEPT WRK-N1
           DISPLAY 'ACCEPT 1: ' WRK-N1
           ACCEPT WRK-N2
           DISPLAY 'ACCEPT 2: ' WRK-N2
           ACCEPT WRK-N3
           DISPLAY 'ACCEPT 3: ' WRK-N3
           ACCEPT WRK-N1
           DISPLAY 'ACCEPT 4: ' WRK-N1
           ACCEPT WRK-N1
           DISPLAY 'ACCEPT 5: ' WRK-N1
           ACCEPT WRK-N3
           DISPLAY 'ACCEPT 6: ' WRK-N3
           STOP RUN.

       0100-CONVERTER.
           MOVE WRK-TXT TO WRK-N1
           MOVE WRK-TXT TO WRK-N2
           MOVE WRK-TXT TO WRK-N3
           DISPLAY '[' WRK-TXT '] ' WRK-N1 ' ' WRK-N2 ' ' WRK-N3.
