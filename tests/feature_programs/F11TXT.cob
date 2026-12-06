       IDENTIFICATION DIVISION.
       PROGRAM-ID. F11TXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-TEXTO                 PIC X(10).
       PROCEDURE DIVISION USING LK-TEXTO.
           INSPECT LK-TEXTO CONVERTING 'abcdefghijklmnopqrstuvwxyz'
                                    TO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
           EXIT PROGRAM.
