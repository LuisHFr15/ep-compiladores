       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT008.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-DATA8                PIC 9(08).
       01  WRK-DATA8-R REDEFINES WRK-DATA8.
           05 WRK-ANO               PIC 9(04).
           05 WRK-MES               PIC 9(02).
           05 WRK-DIA               PIC 9(02).
       01  WRK-DATA6                PIC 9(06).
       01  WRK-DATA6-R REDEFINES WRK-DATA6.
           05 WRK-AA                PIC 9(02).
           05 WRK-MM                PIC 9(02).
           05 WRK-DD                PIC 9(02).
       01  WRK-DIA7                 PIC 9(07).
       01  WRK-DIA7-R REDEFINES WRK-DIA7.
           05 WRK-ANO7              PIC 9(04).
           05 WRK-ORD7              PIC 9(03).
       01  WRK-DIA5                 PIC 9(05).
       01  WRK-SEMANA               PIC 9(01).
       01  WRK-HORA                 PIC 9(08).
       01  WRK-HORA-R REDEFINES WRK-HORA.
           05 WRK-HH                PIC 9(02).
           05 WRK-MI                PIC 9(02).
           05 WRK-SS                PIC 9(02).
           05 WRK-CC                PIC 9(02).
       01  WRK-TEXTO                PIC X(12).
       01  WRK-TAB-DIAS.
           05 FILLER                PIC 9(03) VALUE 000.
           05 FILLER                PIC 9(03) VALUE 031.
           05 FILLER                PIC 9(03) VALUE 059.
           05 FILLER                PIC 9(03) VALUE 090.
           05 FILLER                PIC 9(03) VALUE 120.
           05 FILLER                PIC 9(03) VALUE 151.
           05 FILLER                PIC 9(03) VALUE 181.
           05 FILLER                PIC 9(03) VALUE 212.
           05 FILLER                PIC 9(03) VALUE 243.
           05 FILLER                PIC 9(03) VALUE 273.
           05 FILLER                PIC 9(03) VALUE 304.
           05 FILLER                PIC 9(03) VALUE 334.
       01  WRK-TAB-R REDEFINES WRK-TAB-DIAS.
           05 WRK-ACUM              PIC 9(03) OCCURS 12 TIMES.
       01  WRK-ESPERADO             PIC 9(03).
       01  WRK-RESTO                PIC 9(04).

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           ACCEPT WRK-DATA8 FROM DATE YYYYMMDD
           ACCEPT WRK-DATA6 FROM DATE
           ACCEPT WRK-DIA7 FROM DAY YYYYDDD
           ACCEPT WRK-DIA5 FROM DAY
           ACCEPT WRK-SEMANA FROM DAY-OF-WEEK
           ACCEPT WRK-HORA FROM TIME
           ACCEPT WRK-TEXTO FROM TIME

           IF WRK-ANO >= 2024 AND WRK-MES >= 1 AND WRK-MES <= 12
              AND WRK-DIA >= 1 AND WRK-DIA <= 31
              DISPLAY 'DATA OK'
           ELSE
              DISPLAY 'DATA ERRO ' WRK-DATA8
           END-IF
           IF WRK-AA = WRK-ANO - 2000 AND WRK-MM = WRK-MES
              AND WRK-DD = WRK-DIA
              DISPLAY 'DATA CURTA OK'
           ELSE
              DISPLAY 'DATA CURTA ERRO ' WRK-DATA6
           END-IF
           COMPUTE WRK-ESPERADO = WRK-ACUM(WRK-MES) + WRK-DIA
           DIVIDE WRK-ANO BY 4 GIVING WRK-RESTO REMAINDER WRK-RESTO
           IF WRK-ANO7 = WRK-ANO AND WRK-ORD7 >= WRK-ESPERADO
              AND WRK-ORD7 <= WRK-ESPERADO + 1
              DISPLAY 'DIA DO ANO OK'
           ELSE
              DISPLAY 'DIA DO ANO ERRO ' WRK-DIA7 ' ' WRK-ESPERADO
           END-IF
           IF WRK-DIA5 = WRK-AA * 1000 + WRK-ORD7
              DISPLAY 'DIA CURTO OK'
           ELSE
              DISPLAY 'DIA CURTO ERRO ' WRK-DIA5
           END-IF
           IF WRK-SEMANA >= 1 AND WRK-SEMANA <= 7
              DISPLAY 'SEMANA OK'
           ELSE
              DISPLAY 'SEMANA ERRO ' WRK-SEMANA
           END-IF
           IF WRK-HH < 24 AND WRK-MI < 60 AND WRK-SS < 60
              DISPLAY 'HORA OK'
           ELSE
              DISPLAY 'HORA ERRO ' WRK-HORA
           END-IF
           IF WRK-TEXTO(9:4) = SPACES AND WRK-TEXTO(1:8) IS NUMERIC
              DISPLAY 'TEXTO OK'
           ELSE
              DISPLAY 'TEXTO ERRO [' WRK-TEXTO ']'
           END-IF
           STOP RUN.
