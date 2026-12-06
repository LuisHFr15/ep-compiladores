      IDENTIFICATION DIVISION.
      PROGRAM-ID. "FEAT013".
      *> programa em formato livre (codigo a partir da coluna 7)
      DATA DIVISION.
      WORKING-STORAGE SECTION.
      01  WRK-V                      PIC S9(7)V99.
      01  WRK-M1                     PIC ----,--9.99.
      01  WRK-M2                     PIC ---,---,--9.99.
      01  WRK-M3                     PIC ++,++9.99.
      01  WRK-M4                     PIC -ZZ,ZZ9.99.
      PROCEDURE DIVISION.
      0000-PRINCIPAL.
          MOVE 1234.5 TO WRK-V
          PERFORM 0100-MOSTRAR
          MOVE -1234.5 TO WRK-V
          PERFORM 0100-MOSTRAR
          MOVE 0 TO WRK-V
          PERFORM 0100-MOSTRAR
          MOVE -0.07 TO WRK-V
          PERFORM 0100-MOSTRAR
          MOVE 99999 TO WRK-V
          PERFORM 0100-MOSTRAR
          MOVE -1234567.89 TO WRK-V
          PERFORM 0100-MOSTRAR
          STOP RUN.
      0100-MOSTRAR.
          MOVE WRK-V TO WRK-M1
          MOVE WRK-V TO WRK-M2
          MOVE WRK-V TO WRK-M3
          MOVE WRK-V TO WRK-M4
          DISPLAY "[" WRK-M1 "][" WRK-M2 "][" WRK-M3 "][" WRK-M4 "]".
