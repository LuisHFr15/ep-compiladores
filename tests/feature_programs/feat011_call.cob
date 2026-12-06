       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEAT011.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WRK-A                    PIC 9(03) VALUE 7.
       01  WRK-B                    PIC 9(03) VALUE 5.
       01  WRK-RES                  PIC 9(04) VALUE ZERO.
       01  WRK-TEXTO                PIC X(10) VALUE 'ola mundo'.
       01  WRK-REG.
           05 WRK-REG-ID            PIC 9(03) VALUE 1.
           05 WRK-REG-NOME          PIC X(08) VALUE 'ANA'.
       01  WRK-CONT                 PIC 9(03) VALUE ZERO.
       01  WRK-I                    PIC 9(01).

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           CALL 'F11SOMA' USING WRK-A WRK-B WRK-RES
           DISPLAY 'SOMA: ' WRK-RES ' A=' WRK-A ' B=' WRK-B
           CALL 'F11SOMA' USING BY CONTENT WRK-A BY CONTENT WRK-B
                                BY REFERENCE WRK-RES
           DISPLAY 'SOMA 2: ' WRK-RES ' A=' WRK-A ' B=' WRK-B

           CALL 'F11TXT' USING WRK-TEXTO
           DISPLAY 'TEXTO: [' WRK-TEXTO ']'
           CALL 'F11TXT' USING WRK-REG
           DISPLAY 'REG: [' WRK-REG ']'

           PERFORM VARYING WRK-I FROM 1 BY 1 UNTIL WRK-I > 3
              CALL 'F11CONT' USING WRK-CONT
              DISPLAY 'CONT: ' WRK-CONT
           END-PERFORM

           DISPLAY 'RC ANTES: ' RETURN-CODE
           CALL 'F11RC'
           DISPLAY 'RC DEPOIS: ' RETURN-CODE
           IF RETURN-CODE = 4
              DISPLAY 'RETORNO 4'
           END-IF

           CALL 'F11AUSENTE' USING WRK-A
               ON EXCEPTION DISPLAY 'MODULO AUSENTE'
           END-CALL
           CALL 'F11CONT' USING WRK-CONT
              NOT ON EXCEPTION DISPLAY 'CHAMOU: ' WRK-CONT
           END-CALL

           EXIT PROGRAM
           DISPLAY 'DEPOIS DO EXIT PROGRAM'
           CALL 'F11STOP'
           DISPLAY 'NAO CHEGA AQUI'
           STOP RUN.
