       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEM005.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-ID                   PIC 9(05).
       PROCEDURE DIVISION.
           EXEC SQL
               SELECT ID INTO :WRK-ID FROM CLIENTES
           END-EXEC.
           STOP RUN.
