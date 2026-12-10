       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT004.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ ASSIGN TO 'FEAT004.dat'
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  ARQ.
       01  REG                      PIC X(10).
       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           OPEN OUTPUT ARQ
           MOVE 'UNICO' TO REG
           WRITE REG
           CLOSE ARQ
           OPEN INPUT ARQ
           READ ARQ
           DISPLAY 'LIDO: ' REG
           READ ARQ
           DISPLAY 'NAO CHEGA AQUI'
           STOP RUN.
