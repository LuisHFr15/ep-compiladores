       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT005.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ ASSIGN TO 'FEAT005.idx'
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS CHAVE.
       DATA DIVISION.
       FILE SECTION.
       FD  ARQ.
       01  REG.
           05 CHAVE                 PIC X(05).
           05 DADO                  PIC X(05).
       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           OPEN OUTPUT ARQ
           MOVE 'AAAAA' TO CHAVE
           MOVE 'um' TO DADO
           WRITE REG
           DISPLAY 'GRAVOU ' CHAVE
           WRITE REG
           DISPLAY 'NAO CHEGA AQUI'
           STOP RUN.
