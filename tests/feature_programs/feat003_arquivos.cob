       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT003.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ARQ-SEQ ASSIGN TO 'FEAT003.dat'
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WRK-FS-SEQ.
           SELECT ARQ-IDX ASSIGN TO 'FEAT003.idx'
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-CHAVE
               FILE STATUS IS WRK-FS-IDX.
       DATA DIVISION.
       FILE SECTION.
       FD  ARQ-SEQ.
       01  REG-SEQ                  PIC X(10).
       FD  ARQ-IDX.
       01  REG-IDX.
           05 IDX-CHAVE             PIC X(05).
           05 IDX-DADO              PIC X(05).
       WORKING-STORAGE SECTION.
       01  WRK-FS-SEQ               PIC XX.
       01  WRK-FS-IDX               PIC XX.
       01  WRK-I                    PIC 9(03).

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           PERFORM VARYING WRK-I FROM 1 BY 1 UNTIL WRK-I > 100
              OPEN INPUT ARQ-SEQ
           END-PERFORM
           DISPLAY 'INPUT SEM ARQUIVO (100x): ' WRK-FS-SEQ
           OPEN EXTEND ARQ-SEQ
           DISPLAY 'EXTEND SEM ARQUIVO: ' WRK-FS-SEQ
           OPEN OUTPUT ARQ-SEQ
           DISPLAY 'OUTPUT: ' WRK-FS-SEQ
           OPEN OUTPUT ARQ-SEQ
           DISPLAY 'OUTPUT DE NOVO: ' WRK-FS-SEQ
           MOVE 'PRIMEIRO' TO REG-SEQ
           WRITE REG-SEQ
           DISPLAY 'WRITE: ' WRK-FS-SEQ
           READ ARQ-SEQ
           DISPLAY 'READ EM OUTPUT: ' WRK-FS-SEQ
           CLOSE ARQ-SEQ
           DISPLAY 'CLOSE: ' WRK-FS-SEQ
           CLOSE ARQ-SEQ
           DISPLAY 'CLOSE DE NOVO: ' WRK-FS-SEQ
           OPEN EXTEND ARQ-SEQ
           DISPLAY 'EXTEND COM ARQUIVO: ' WRK-FS-SEQ
           MOVE 'SEGUNDO' TO REG-SEQ
           WRITE REG-SEQ
           CLOSE ARQ-SEQ
           OPEN INPUT ARQ-SEQ
           WRITE REG-SEQ
           DISPLAY 'WRITE EM INPUT: ' WRK-FS-SEQ
           READ ARQ-SEQ
           DISPLAY 'READ 1: ' WRK-FS-SEQ ' ' REG-SEQ
           READ ARQ-SEQ
           DISPLAY 'READ 2: ' WRK-FS-SEQ ' ' REG-SEQ
           READ ARQ-SEQ
           DISPLAY 'READ 3: ' WRK-FS-SEQ
           READ ARQ-SEQ
           DISPLAY 'READ 4: ' WRK-FS-SEQ
           CLOSE ARQ-SEQ

           OPEN OUTPUT ARQ-IDX
           MOVE 'AAAAA' TO IDX-CHAVE
           MOVE 'um' TO IDX-DADO
           WRITE REG-IDX
               INVALID KEY DISPLAY 'CHAVE REPETIDA AAAAA'
           END-WRITE
           MOVE 'BBBBB' TO IDX-CHAVE
           MOVE 'dois' TO IDX-DADO
           WRITE REG-IDX
               INVALID KEY DISPLAY 'CHAVE REPETIDA BBBBB'
           END-WRITE
           MOVE 'AAAAA' TO IDX-CHAVE
           WRITE REG-IDX
               INVALID KEY DISPLAY 'CHAVE REPETIDA AAAAA'
           END-WRITE
           DISPLAY 'WRITE DUPLICADO: ' WRK-FS-IDX
           CLOSE ARQ-IDX
           OPEN I-O ARQ-IDX
           MOVE 'ZZZZZ' TO IDX-CHAVE
           READ ARQ-IDX
               INVALID KEY DISPLAY 'NAO ACHOU ZZZZZ'
           END-READ
           DISPLAY 'READ CHAVE: ' WRK-FS-IDX
           MOVE 'BBBBB' TO IDX-CHAVE
           READ ARQ-IDX
               INVALID KEY DISPLAY 'NAO ACHOU BBBBB'
               NOT INVALID KEY DISPLAY 'ACHOU ' IDX-CHAVE ' ' IDX-DADO
           END-READ
           MOVE 'CCCCC' TO IDX-CHAVE
           MOVE 'tres' TO IDX-DADO
           WRITE REG-IDX
           STOP RUN.
